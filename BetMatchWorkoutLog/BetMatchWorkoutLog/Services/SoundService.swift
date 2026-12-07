import AVFoundation

nonisolated enum JournalSound: String, CaseIterable, Sendable {
    case bell
    case tap
    case tab
    case nib
    case stamp
    case save
    case remove
    case page
    case toggle
    case slip
}

final class SoundService {
    static let shared = SoundService()

    var isEnabled = true

    private let deck = SoundDeck()

    private init() {}

    func play(_ sound: JournalSound, force: Bool = false) {
        guard isEnabled || force else { return }
        deck.play(sound)
    }
}

nonisolated final class SoundDeck: @unchecked Sendable {
    private let queue = DispatchQueue(label: "journal.sound.deck", qos: .userInitiated)
    private var players: [JournalSound: AVAudioPlayer] = [:]

    init() {
        queue.async { self.prepare() }
    }

    func play(_ sound: JournalSound) {
        queue.async {
            guard let player = self.players[sound] else { return }
            player.currentTime = 0
            player.play()
        }
    }

    private func prepare() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
        for sound in JournalSound.allCases {
            guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "m4a"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            player.volume = sound == .bell ? 0.8 : 0.6
            players[sound] = player
        }
    }
}
