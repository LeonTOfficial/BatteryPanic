import AppKit
import AVFoundation
import Foundation

final class SirenTonePlayer {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var isPrepared = false
    private var playbackFormat: AVAudioFormat?

    func play(looping: Bool = false) {
        do {
            try prepareIfNeeded()
            guard let playbackFormat else {
                NSSound.beep()
                return
            }

            player.stop()
            let options: AVAudioPlayerNodeBufferOptions = looping ? [.loops, .interrupts] : .interrupts
            player.scheduleBuffer(makeSirenBuffer(format: playbackFormat), at: nil, options: options, completionHandler: nil)
            player.play()
        } catch {
            NSSound.beep()
        }
    }

    func stop() {
        player.stop()
    }

    private func prepareIfNeeded() throws {
        guard !isPrepared else {
            if !engine.isRunning {
                try engine.start()
            }
            return
        }

        let outputFormat = engine.outputNode.outputFormat(forBus: 0)
        let sampleRate = outputFormat.sampleRate > 0 ? outputFormat.sampleRate : 44_100
        let channelCount = max(outputFormat.channelCount, AVAudioChannelCount(2))
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channelCount)

        guard let format else {
            throw SirenToneError.couldNotCreateAudioFormat
        }

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        player.volume = 0.88
        playbackFormat = format
        try engine.start()
        isPrepared = true
    }

    private func makeSirenBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let duration = 1.8
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let channelData = buffer.floatChannelData else { return buffer }

        var phase = 0.0
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let sweep = (sin(t * Double.pi * 2.0 * 1.4) + 1.0) / 2.0
            let frequency = 520.0 + (sweep * 560.0)
            phase += (2.0 * Double.pi * frequency) / sampleRate

            let attack = min(1.0, t / 0.05)
            let release = min(1.0, (duration - t) / 0.18)
            let envelope = max(0.0, min(attack, release))
            let harmonic = sin(phase * 1.995) * 0.20
            let pulseGate = 0.62 + (0.38 * pow((sin(t * Double.pi * 7.0) + 1.0) / 2.0, 1.8))
            let sample = Float((sin(phase) + harmonic) * 0.32 * envelope * pulseGate)

            for channelIndex in 0..<Int(format.channelCount) {
                channelData[channelIndex][frame] = sample
            }
        }

        return buffer
    }
}

private enum SirenToneError: Error {
    case couldNotCreateAudioFormat
}

final class ChimeTonePlayer {
    private struct Note {
        let start: Double
        let duration: Double
        let frequency: Double
        let amplitude: Double
    }

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var isPrepared = false
    private var playbackFormat: AVAudioFormat?

    func playWarmWarning(looping: Bool) {
        play(notes: warmWarningNotes, duration: 2.15, looping: looping)
    }

    func playChargeConfirmation() {
        play(notes: chargeConfirmationNotes, duration: 1.65, looping: false)
    }

    func playWinterBells(looping: Bool) {
        play(notes: winterBellNotes, duration: 2.85, looping: looping)
    }

    func stop() {
        player.stop()
    }

    private func play(notes: [Note], duration: Double, looping: Bool) {
        do {
            try prepareIfNeeded()
            guard let playbackFormat else {
                NSSound.beep()
                return
            }

            player.stop()
            let options: AVAudioPlayerNodeBufferOptions = looping ? [.loops, .interrupts] : .interrupts
            let buffer = makeChimeBuffer(
                format: playbackFormat,
                notes: notes,
                duration: duration
            )
            player.scheduleBuffer(buffer, at: nil, options: options, completionHandler: nil)
            player.play()
        } catch {
            NSSound.beep()
        }
    }

    private func prepareIfNeeded() throws {
        guard !isPrepared else {
            if !engine.isRunning {
                try engine.start()
            }
            return
        }

        let outputFormat = engine.outputNode.outputFormat(forBus: 0)
        let sampleRate = outputFormat.sampleRate > 0 ? outputFormat.sampleRate : 44_100
        let channelCount = max(outputFormat.channelCount, AVAudioChannelCount(2))
        guard let format = AVAudioFormat(
            standardFormatWithSampleRate: sampleRate,
            channels: channelCount
        ) else {
            throw SirenToneError.couldNotCreateAudioFormat
        }

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        player.volume = 0.78
        playbackFormat = format
        try engine.start()
        isPrepared = true
    }

    private func makeChimeBuffer(
        format: AVAudioFormat,
        notes: [Note],
        duration: Double
    ) -> AVAudioPCMBuffer {
        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let channelData = buffer.floatChannelData else { return buffer }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            var mixedSample = 0.0

            for note in notes {
                let localTime = time - note.start
                guard localTime >= 0, localTime <= note.duration else { continue }

                let attack = min(1.0, localTime / 0.018)
                let decay = pow(max(0, 1 - (localTime / note.duration)), 2.15)
                let envelope = attack * decay
                let phase = 2 * Double.pi * note.frequency * localTime
                let bell = sin(phase)
                    + (sin(phase * 2.01) * 0.28)
                    + (sin(phase * 3.98) * 0.09)
                mixedSample += bell * note.amplitude * envelope
            }

            let sample = Float(max(-0.72, min(0.72, mixedSample)))
            for channelIndex in 0..<Int(format.channelCount) {
                channelData[channelIndex][frame] = sample
            }
        }

        return buffer
    }

    private var warmWarningNotes: [Note] {
        [
            Note(start: 0.00, duration: 0.82, frequency: 659.25, amplitude: 0.24),
            Note(start: 0.24, duration: 0.92, frequency: 783.99, amplitude: 0.22),
            Note(start: 0.58, duration: 1.12, frequency: 587.33, amplitude: 0.20)
        ]
    }

    private var chargeConfirmationNotes: [Note] {
        [
            Note(start: 0.00, duration: 0.72, frequency: 523.25, amplitude: 0.19),
            Note(start: 0.18, duration: 0.76, frequency: 659.25, amplitude: 0.20),
            Note(start: 0.38, duration: 0.82, frequency: 783.99, amplitude: 0.22),
            Note(start: 0.66, duration: 0.90, frequency: 1_046.50, amplitude: 0.21)
        ]
    }

    private var winterBellNotes: [Note] {
        [
            Note(start: 0.00, duration: 0.52, frequency: 659.25, amplitude: 0.18),
            Note(start: 0.24, duration: 0.52, frequency: 659.25, amplitude: 0.18),
            Note(start: 0.48, duration: 0.78, frequency: 659.25, amplitude: 0.20),
            Note(start: 0.94, duration: 0.52, frequency: 659.25, amplitude: 0.18),
            Note(start: 1.18, duration: 0.52, frequency: 659.25, amplitude: 0.18),
            Note(start: 1.42, duration: 0.78, frequency: 659.25, amplitude: 0.20),
            Note(start: 1.84, duration: 0.58, frequency: 659.25, amplitude: 0.18),
            Note(start: 2.08, duration: 0.58, frequency: 783.99, amplitude: 0.20),
            Note(start: 2.32, duration: 0.50, frequency: 523.25, amplitude: 0.18),
            Note(start: 2.52, duration: 0.32, frequency: 587.33, amplitude: 0.17),
            Note(start: 2.68, duration: 0.17, frequency: 659.25, amplitude: 0.20),
        ]
    }
}
