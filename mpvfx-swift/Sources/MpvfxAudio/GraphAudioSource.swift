//===----------------------------------------------------------------------===//
//
// This source file is part of MpVFX.
//
// Copyright (c) 2026 Arshiya Rahgozar.
//
// Licensed under either of the Apache License, Version 2.0 (LICENSE-APACHE or
// http://www.apache.org/licenses/LICENSE-2.0) or the MIT license (LICENSE-MIT
// or http://opensource.org/licenses/MIT), at your option.
//
// SPDX-License-Identifier: MIT OR Apache-2.0
//
//===----------------------------------------------------------------------===//
import Foundation
import MpvfxAudioGraph

/// Live-playback front end for `AudioGraphRenderer`. Thread-safe: the feeder thread seeks and renders while the
/// session's graph worker swaps in an edited project; the UI thread only sets the transport gain and mute, which
/// never wait on the graph.
///
/// Exactness: the graph is a strictly in-order pull from frame 0 (FX state, quanta alignment and envelopes
/// are all counted from frame 0), so a seek is a *pre-roll*: render, and discard, up to the target. A forward
/// seek continues from the current position (identical stream, cheaper); a backward seek, or a rebuilt
/// project, starts a fresh renderer at frame 0. Output at gain 1 / unmuted is bit-identical to `renderAll()`,
/// except inside the `declickFrames` after a live change: a rebuilt graph crossfades in from the old one, a transport
/// gain or mute change ramps (after the window the output is exact again), and an in-place parameter glides
/// (`LiveEdit`; the filters keep their state, so it settles onto the export render rather than matching it).
public final class GraphAudioSource: AudioRenderSource, @unchecked Sendable {
    public static let quantum = 128
    /// Frames per pre-roll pull (any partition gives the same samples; big chunks are just faster).
    public static let preRollChunk = 1 << 16

    public struct PreRoll: Equatable, Sendable {
        public var fromFrame: Int, targetFrame: Int, seconds: Double
        public var framesRendered: Int { targetFrame - fromFrame }
    }

    public let format: AudioFormat
    let lock = NSLock()
    public private(set) var project: AudioGraphProject
    var renderer: AudioGraphRenderer { didSet { publishFxMeters() } }
    var gain = 1.0, isMuted = false
    var lastPreRoll_: PreRoll?

    public init(project: AudioGraphProject) {
        precondition(project.sampleRate.rounded() == project.sampleRate, "integral sample rate")
        format = AudioFormat(sampleRate: Int(project.sampleRate), channels: 2)
        self.project = project
        renderer = Self.liveRenderer(project)
        publishFxMeters()
    }

    private static func liveRenderer(_ project: AudioGraphProject) -> AudioGraphRenderer {
        let renderer = AudioGraphRenderer(project)
        // Capture through pre-roll too: a bus may already have pulled future input. Only render publishes it.
        renderer.collectsMeters = true
        return renderer
    }

    /// Transport gain/mute have their own lock: the UI sets them every tick, and must never wait behind a seek
    /// pre-roll or a swap that holds `lock`.
    let gainLock = NSLock()
    public var masterGain: Double {
        get { gainLock.lock(); defer { gainLock.unlock() }; return gain }
        set { gainLock.lock(); gain = newValue; gainLock.unlock() }
    }
    public var muted: Bool {
        get { gainLock.lock(); defer { gainLock.unlock() }; return isMuted }
        set { gainLock.lock(); isMuted = newValue; gainLock.unlock() }
    }
    /// Next frame the graph will render.
    public var position: Int { lock.lock(); defer { lock.unlock() }; return renderer.position }
    /// Last block actually pulled by playback; never publishes seek pre-roll meters.
    public var meters: [String: AudioGraphRenderer.Meter] { meterLock.lock(); defer { meterLock.unlock() }; return liveMeters }
    private let meterLock = NSLock()
    private var liveMeters: [String: AudioGraphRenderer.Meter] = [:]
    private var meterGeneration = 0
    private var metersStopped = false

    public func playbackStopped() { resetMeters(stopped: true) }

    // MARK: FX rack meters

    private var fxMeterOwners: [String: AudioGraphRenderer.FxMeterOwner] = [:]
    private var fxMetersOn = false
    private var watchedSpectrum: (owner: String, nodeIndex: Int)?

    /// Whether the chains publish their levels and gain reduction while they render. Off until the Audio FX rack is
    /// showing; an export never turns it on.
    public var collectsFxMeters: Bool {
        get { meterLock.lock(); defer { meterLock.unlock() }; return fxMetersOn }
        set {
            meterLock.lock(); defer { meterLock.unlock() }
            fxMetersOn = newValue
            for owner in fxMeterOwners.values { owner.meters.isEnabled = newValue }
        }
    }

    /// The running graph's chains, after every swap of the renderer. The feeder only ever writes into each chain's
    /// rings; this registry is what the UI looks a rack up by, under its own small lock.
    private func publishFxMeters() {
        let owners = renderer.fxMeterOwners
        meterLock.lock(); defer { meterLock.unlock() }
        fxMeterOwners = owners
        for (name, owner) in owners {
            owner.meters.isEnabled = fxMetersOn
            owner.meters.watchedNode.store(watchedSpectrum.flatMap { $0.owner == name ? $0.nodeIndex : nil } ?? -1, ordering: .relaxed)
        }
    }

    /// Which module of a rack (`clip:<id>` or `bus:<id>`, by its place among the enabled modules) has its input and output
    /// analysed into a spectrum; nil stops it. One module is watched across all racks, because each analysis costs a
    /// 4096-point transform per 2048 frames on the feeder.
    public func watchSpectrum(owner: String, nodeIndex: Int?) {
        meterLock.lock(); defer { meterLock.unlock() }
        for (name, entry) in fxMeterOwners { entry.meters.watchedNode.store(name == owner ? (nodeIndex ?? -1) : -1, ordering: .relaxed) }
        watchedSpectrum = nodeIndex.map { (owner, $0) }
    }

    /// The input and output spectra (`SpectrumAnalyzer.bandCount` bands in dBFS) of the watched module for the sound
    /// heard at `time` seconds.
    public func fxSpectrum(owner: String, at time: Double) -> (input: FxSpectrumReading?, output: FxSpectrumReading?)? {
        meterLock.lock(); let entry = fxMeterOwners[owner]; meterLock.unlock()
        guard let entry, time.isFinite else { return nil }
        let frame = Int((max(0, time) * Double(format.sampleRate)).rounded()) - entry.startFrame
        return (entry.meters.spectrumInput.reading(atOrBefore: frame), entry.meters.spectrumOutput.reading(atOrBefore: frame))
    }

    /// The levels and gain reduction of one rack (`clip:<id>` or `bus:<id>`) for the sound being heard at `time`
    /// seconds, which is `AudioPlayback.currentTime`, not the newest block the feeder has queued. Safe to call from
    /// the UI thread while the feeder renders: it takes only the registry lock and reads the lock-free rings.
    public func fxMeters(owner: String, at time: Double) -> FxMeterSnapshot? {
        meterLock.lock(); let entry = fxMeterOwners[owner]; meterLock.unlock()
        guard let entry, time.isFinite else { return nil }
        let frame = Int((max(0, time) * Double(format.sampleRate)).rounded()) - entry.startFrame
        return entry.meters.snapshot(atOrBefore: frame)
    }

    private func resetMeters(stopped: Bool) {
        meterLock.lock()
        liveMeters = [:]; meterGeneration += 1; metersStopped = stopped
        meterLock.unlock()
    }
    public var lastPreRoll: PreRoll? { lock.lock(); defer { lock.unlock() }; return lastPreRoll_ }

    public func seek(_ t: Double) { seek(frame: Int(((t.isFinite ? max(0, t) : 0) * project.sampleRate).rounded())) }

    public func seek(frame target: Int) {
        resetMeters(stopped: false)
        lock.lock(); defer { lock.unlock() }
        seekGeneration += 1
        // A seek starts a new stream (the device was flushed, or the loop wrapped): nothing to fade from.
        fadingOut = nil; renderedSinceSeek = false
        gainLock.lock(); appliedGain = nil; gainRamp = nil; gainLock.unlock()
        let t = max(0, min(target, renderer.totalFrames))
        if target < renderer.position, let a = armed, a.version == projectVersion, a.renderer.position == t {
            // The loop start, pre-rolled in the background: the wrap is a pointer swap, not a pre-roll from frame 0.
            renderer = a.renderer; armed = nil
            lastPreRoll_ = PreRoll(fromFrame: t, targetFrame: t, seconds: 0)
            return
        }
        preRoll(to: target, fresh: target < renderer.position)
    }

    // MARK: Loop start, ready in advance

    /// A renderer pre-rolled to a frame a seek is expected to land on (the loop start), built from `project` at
    /// `version`. Bit-identical to what `seek` would build there, so using it changes no sample.
    var armed: (renderer: AudioGraphRenderer, version: Int)?
    /// Bumped whenever the running graph changes (rebuild or in-place parameters): an armed renderer from an older
    /// project is never used.
    var projectVersion = 0
    var arming: (frame: Int, version: Int)?
    let armQueue = DispatchQueue(label: "mpvfx.audio.loop-start", qos: .userInitiated)

    public func prepareSeek(_ t: Double) {
        let frame = Int(((t.isFinite ? max(0, t) : 0) * project.sampleRate).rounded())
        lock.lock()
        let target = min(frame, renderer.totalFrames), version = projectVersion, p = project
        if let a = armed, a.version == version, a.renderer.position == target { lock.unlock(); return }
        if let a = arming, a.frame == target, a.version == version { lock.unlock(); return }
        arming = (target, version)
        lock.unlock()
        armQueue.async { [weak self] in
            let r = Self.liveRenderer(p)
            var left = target
            while left > 0 {
                let n = min(left, Self.preRollChunk); _ = r.render(n); left -= n
                guard let self else { return }
                self.lock.lock(); let stale = self.projectVersion != version; self.lock.unlock()
                if stale { self.lock.lock(); if self.arming?.version == version { self.arming = nil }; self.lock.unlock(); return }
            }
            guard let self else { return }
            self.lock.lock()
            if self.projectVersion == version { self.armed = (r, version) }
            if self.arming?.frame == target && self.arming?.version == version { self.arming = nil }
            self.lock.unlock()
        }
    }

    /// What the last `replace` did.
    public enum ReplaceOutcome: Equatable, Sendable {
        /// Only live-editable values changed: the running graph took them (AudioGraphRenderer.applyParameterEdits).
        case parametersInPlace
        /// A new graph was built, pre-rolled from frame 0 off the lock, and swapped in at the playing position.
        case rebuilt
    }
    public private(set) var lastReplace: ReplaceOutcome?
    /// Serialises replaces (the session's graph worker is the only caller in the app; tests may race).
    let replaceLock = NSLock()
    /// Bumped by every seek, so a replace that was pre-rolling toward a position that no longer exists restarts.
    var seekGeneration = 0
    /// Counts `replace` calls and `supersedeReplace`; a replace still pre-rolling when the count moves gives up
    /// (a newer edit wins). Its own lock, so the UI can bump it without waiting on the graph.
    let ticketLock = NSLock()
    var replaceRequests = 0
    func currentTicket() -> Int { ticketLock.lock(); defer { ticketLock.unlock() }; return replaceRequests }

    /// Tells a replace that is still pre-rolling to give up: a newer edit is on its way. Never blocks.
    public func supersedeReplace() { ticketLock.lock(); replaceRequests += 1; ticketLock.unlock() }
    /// Frames a replace may still render while holding the lock to catch up before the swap (~43 ms at 48 kHz).
    public static let swapCatchUpFrames = 1 << 11

    /// Swap in a rebuilt project (document edit) at the current position. Never call this on the UI thread with
    /// a structural change: the new graph is pre-rolled from frame 0, which costs time proportional to the
    /// playhead. That work runs off the lock, so `render` (the feeder) keeps playing the old graph until the new
    /// one has caught up; only the last few quanta and the swap itself are done under the lock.
    /// Parameter-only edits are applied to the running graph instead (no pre-roll).
    public func replace(_ newProject: AudioGraphProject) {
        ticketLock.lock(); replaceRequests += 1; let ticket = replaceRequests; ticketLock.unlock()
        replaceLock.lock(); defer { replaceLock.unlock() }
        if currentTicket() != ticket { return }   // superseded while waiting
        lock.lock()
        if renderer.applyParameterEdits(newProject) {
            project = newProject
            projectVersion += 1
            lastReplace = .parametersInPlace
            lock.unlock()
            return
        }
        lock.unlock()
        let start = DispatchTime.now().uptimeNanoseconds
        var fresh = Self.liveRenderer(newProject)
        while true {
            if currentTicket() != ticket { return }
            lock.lock()
            let target = min(renderer.position, fresh.totalFrames), gen = seekGeneration
            if target < fresh.position { lock.unlock(); fresh = Self.liveRenderer(newProject); continue }   // seeked backward meanwhile
            if target - fresh.position <= Self.swapCatchUpFrames {
                var left = target - fresh.position
                while left > 0 { let n = min(left, Self.preRollChunk); _ = fresh.render(n); left -= n }
                project = newProject
                // Mid-fade, what is heard is still a blend: the new graph fades in over that blend, not over the old one.
                if renderedSinceSeek { fadingOut = SwapFade(outgoing: OutgoingGraph(renderer, under: fadingOut), frames: declickFrames) }
                renderer = fresh
                projectVersion += 1
                lastReplace = .rebuilt
                lastPreRoll_ = PreRoll(fromFrame: 0, targetFrame: target, seconds: Double(DispatchTime.now().uptimeNanoseconds - start) / 1e9)
                lock.unlock()
                return
            }
            lock.unlock()
            // Pre-roll toward where playback is now, without the lock; the loop re-checks how far it moved.
            var left = target - fresh.position
            while left > 0 {
                let n = min(left, Self.preRollChunk); _ = fresh.render(n); left -= n
                lock.lock(); let moved = seekGeneration != gen; lock.unlock()
                if currentTicket() != ticket { return }
                if moved { break }
            }
        }
    }

    func preRoll(to target0: Int, fresh: Bool) {
        let start = DispatchTime.now().uptimeNanoseconds
        if fresh { renderer = Self.liveRenderer(project) }
        let from = renderer.position
        let target = max(from, min(target0, renderer.totalFrames))
        var left = target - from
        while left > 0 { let n = min(left, Self.preRollChunk); _ = renderer.render(n); left -= n }
        lastPreRoll_ = PreRoll(fromFrame: from, targetFrame: target, seconds: Double(DispatchTime.now().uptimeNanoseconds - start) / 1e9)
    }

    // MARK: Declicking

    /// Frames a rebuilt graph crossfades in over, and a transport gain or mute change ramps over (20 ms at 48 kHz).
    public var declickFrames: Int { LiveEdit.glideFrames(Double(format.sampleRate)) }
    /// What a rebuild replaced, still rendering at the same position while the new graph fades in.
    var fadingOut: SwapFade?
    var renderedSinceSeek = false
    /// The transport gain the last rendered frame had, and the ramp toward a new one (`gainLock`).
    var appliedGain: Float?
    var gainRamp: LiveGlide?

    /// A crossfade in flight: the newer graph's weight over `outgoing` rises from 0 to 1.
    struct SwapFade {
        let outgoing: OutgoingGraph
        var glide: LiveGlide
        init(outgoing: OutgoingGraph, frames: Int) { self.outgoing = outgoing; glide = LiveGlide(from: 0, to: 1, frames: frames) }

        /// Blends `out` (the newer graph's block) over the outgoing sound, in place; false once the fade is done.
        mutating func blend(_ out: inout [Float], _ frames: Int) -> Bool {
            let old = outgoing.render(frames)
            for k in 0..<frames {
                let w = glide.next()
                out[2 * k] = old[2 * k] + (out[2 * k] - old[2 * k]) * w
                out[2 * k + 1] = old[2 * k + 1] + (out[2 * k + 1] - old[2 * k + 1]) * w
            }
            return !glide.finished
        }
    }

    /// The sound a swap replaced: a renderer, itself still fading in over an older sound when the swap came mid-fade.
    final class OutgoingGraph {
        let renderer: AudioGraphRenderer
        var under: SwapFade?
        init(_ renderer: AudioGraphRenderer, under: SwapFade?) { self.renderer = renderer; self.under = under }

        /// `frames` interleaved stereo frames (silence past the end), blended over `under` while its fade lasts.
        func render(_ frames: Int) -> [Float] {
            var out = renderer.render(frames)
            if out.count < frames * 2 { out += [Float](repeating: 0, count: frames * 2 - out.count) }
            if var u = under { under = u.blend(&out, frames) ? u : nil }
            return out
        }
    }

    public func render(frames: Int) -> [Float] {
        meterLock.lock(); let generation = meterGeneration; meterLock.unlock()
        lock.lock()
        var out = renderer.render(frames)
        if out.count < frames * 2 { out += [Float](repeating: 0, count: frames * 2 - out.count) } // past the end: silence
        if fadingOut != nil { crossfadeFromOldGraph(&out, frames) }
        meterLock.lock()
        if generation == meterGeneration && !metersStopped { liveMeters = renderer.meters }
        meterLock.unlock()
        renderedSinceSeek = true
        lock.unlock()
        applyTransportGain(&out, frames)
        return out
    }

    /// A rebuilt graph (bypass, add, remove, reorder, a parameter that cannot change in place) is not switched in at
    /// one sample: for `declickFrames` the old graph keeps rendering and the output crossfades linearly from it to
    /// the new one, which is then heard alone, sample-identical to the export render. Under `lock`.
    private func crossfadeFromOldGraph(_ out: inout [Float], _ frames: Int) {
        guard var fade = fadingOut else { return }
        fadingOut = fade.blend(&out, frames) ? fade : nil
    }

    /// Transport gain and mute: a change ramps linearly over `declickFrames` from the gain the stream had; the first
    /// block after a seek takes the gain as it is.
    private func applyTransportGain(_ out: inout [Float], _ frames: Int) {
        gainLock.lock(); defer { gainLock.unlock() }
        let target: Float = isMuted ? 0 : Float(gain)
        let current = appliedGain ?? target
        if target != (gainRamp?.to ?? current) { gainRamp = LiveGlide(from: current, to: target, frames: declickFrames) }
        guard var ramp = gainRamp else {
            appliedGain = target
            if target != 1 { for i in out.indices { out[i] *= target } }
            return
        }
        var g = current
        for k in 0..<frames { g = ramp.next(); out[2 * k] *= g; out[2 * k + 1] *= g }
        appliedGain = g
        gainRamp = ramp.finished ? nil : ramp
    }
}
