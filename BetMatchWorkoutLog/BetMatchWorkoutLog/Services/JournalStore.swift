import Foundation
import Combine

final class JournalStore: ObservableObject {
    static let shared = JournalStore()

    @Published private(set) var sessions: [WorkoutSession] = []
    @Published private(set) var names: [ExerciseName] = []
    @Published private(set) var weekNotes: [String: String] = [:]
    @Published var pendingExercise = ""

    @Published var settings = JournalSettings() {
        didSet {
            SoundService.shared.isEnabled = settings.soundsOn
            persist()
        }
    }

    @Published var draft = WorkoutSession.blank(on: .now, place: .gym, spot: "") {
        didSet { persist() }
    }

    private let fileURL: URL
    private var isRestoring = false

    private init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent("journal.json")
        restore()
    }

    static func key(_ title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func startOfDay(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    var sortedSessions: [WorkoutSession] {
        sessions.sorted { ($0.date, $0.savedAt) > ($1.date, $1.savedAt) }
    }

    var visibleNames: [ExerciseName] {
        names
            .filter { !$0.isHidden }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var hiddenNames: [ExerciseName] {
        names
            .filter(\.isHidden)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var patternSession: WorkoutSession? {
        sessions.first(where: \.isPattern)
    }

    var usedExerciseTitles: [String] {
        var seen = Set<String>()
        var titles: [String] = []
        for session in sortedSessions {
            for line in session.lines {
                let key = Self.key(line.exercise)
                if !key.isEmpty, !seen.contains(key) {
                    seen.insert(key)
                    titles.append(line.exercise.trimmingCharacters(in: .whitespacesAndNewlines))
                }
            }
        }
        return titles
    }

    func session(id: UUID) -> WorkoutSession? {
        sessions.first { $0.id == id }
    }

    func name(id: UUID) -> ExerciseName? {
        names.first { $0.id == id }
    }

    func sessions(on day: Date) -> [WorkoutSession] {
        let start = Self.startOfDay(day)
        return sortedSessions.filter { Self.startOfDay($0.date) == start }
    }

    func previousEntry(for exercise: String, before reference: WorkoutSession) -> LineEntry? {
        let key = Self.key(exercise)
        guard !key.isEmpty else { return nil }
        let referenceDay = Self.startOfDay(reference.date)
        let earlier = sortedSessions.filter { session in
            guard session.id != reference.id else { return false }
            let day = Self.startOfDay(session.date)
            return day < referenceDay || (day == referenceDay && session.savedAt < reference.savedAt)
        }
        for session in earlier {
            let matches = session.lines.filter { Self.key($0.exercise) == key }
            if let line = matches.last(where: \.hasNumbers) ?? matches.last {
                return LineEntry(line: line, session: session)
            }
        }
        return nil
    }

    func isProgress(_ line: SetLine, over previous: SetLine) -> Bool {
        guard line.hasNumbers, previous.hasNumbers else { return false }
        let weight = line.weight ?? 0
        let previousWeight = previous.weight ?? 0
        let reps = line.reps ?? 0
        let previousReps = previous.reps ?? 0
        return weight > previousWeight || (weight == previousWeight && reps > previousReps)
    }

    func history(for exercise: String) -> [LineEntry] {
        let key = Self.key(exercise)
        return sortedSessions.flatMap { session in
            session.lines
                .filter { Self.key($0.exercise) == key }
                .reversed()
                .map { LineEntry(line: $0, session: session) }
        }
    }

    func addDraftLine(_ line: SetLine) {
        draft.lines.append(line)
    }

    func updateDraftLine(_ line: SetLine) {
        guard let index = draft.lines.firstIndex(where: { $0.id == line.id }) else { return }
        draft.lines[index] = line
    }

    func removeDraftLine(id: UUID) {
        draft.lines.removeAll { $0.id == id }
    }

    func clearDraft() {
        draft.lines = []
        draft.note = ""
    }

    func updateDraftPlace(date: Date, place: TrainingPlace, spot: String) {
        draft.date = Self.startOfDay(date)
        draft.place = place
        draft.spot = spot.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func moveDraft(to day: Date) {
        draft.date = Self.startOfDay(day)
    }

    @discardableResult
    func saveDraft() -> WorkoutSession? {
        var session = draft
        session.lines = draft.lines.filter { !Self.key($0.exercise).isEmpty }
        guard !session.lines.isEmpty else { return nil }
        session.id = UUID()
        session.date = Self.startOfDay(session.date)
        session.savedAt = .now
        sessions.append(session)
        session.lines.forEach { ensureName($0.exercise) }
        draft = .blank(on: Self.startOfDay(.now), place: settings.usualPlace, spot: settings.usualSpot)
        persist()
        return session
    }

    func updateSession(_ session: WorkoutSession) {
        guard let index = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        var updated = session
        updated.date = Self.startOfDay(session.date)
        sessions[index] = updated
        updated.lines.forEach { ensureName($0.exercise) }
        persist()
    }

    func deleteSession(id: UUID) {
        sessions.removeAll { $0.id == id }
        persist()
    }

    func togglePattern(id: UUID) {
        let isPattern = session(id: id)?.isPattern ?? false
        for index in sessions.indices {
            sessions[index].isPattern = !isPattern && sessions[index].id == id
        }
        persist()
    }

    func copyLinesToDraft(from id: UUID) {
        guard let source = session(id: id) else { return }
        draft.lines.append(contentsOf: source.lines.map { SetLine(exercise: $0.exercise, weight: $0.weight, reps: $0.reps) })
    }

    func layDownPattern() {
        guard let pattern = patternSession else { return }
        copyLinesToDraft(from: pattern.id)
    }

    @discardableResult
    func addName(_ title: String) -> Bool {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return false }
        if let index = names.firstIndex(where: { Self.key($0.title) == Self.key(clean) }) {
            guard names[index].isHidden else { return false }
            names[index].isHidden = false
            persist()
            return true
        }
        names.append(ExerciseName(title: clean, isBuiltIn: false, isHidden: false))
        persist()
        return true
    }

    func ensureName(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !names.contains(where: { Self.key($0.title) == Self.key(clean) }) else { return }
        names.append(ExerciseName(title: clean, isBuiltIn: false, isHidden: false))
    }

    @discardableResult
    func renameName(id: UUID, to title: String) -> Bool {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, let index = names.firstIndex(where: { $0.id == id }) else { return false }
        let collides = names.contains { $0.id != id && Self.key($0.title) == Self.key(clean) }
        guard !collides else { return false }
        let old = names[index].title
        names[index].title = clean
        rewriteLines(from: old, to: clean)
        persist()
        return true
    }

    func setHidden(id: UUID, hidden: Bool) {
        guard let index = names.firstIndex(where: { $0.id == id }) else { return }
        names[index].isHidden = hidden
        persist()
    }

    func deleteName(id: UUID) {
        names.removeAll { $0.id == id && !$0.isBuiltIn }
        persist()
    }

    func mergeName(sourceID: UUID, into targetID: UUID) {
        guard let source = name(id: sourceID), let target = name(id: targetID), sourceID != targetID else { return }
        rewriteLines(from: source.title, to: target.title)
        if source.isBuiltIn {
            setHidden(id: sourceID, hidden: true)
        } else {
            names.removeAll { $0.id == sourceID }
        }
        persist()
    }

    func weekNote(for weekStart: Date) -> String {
        weekNotes[noteKey(weekStart)] ?? ""
    }

    func setWeekNote(_ text: String, for weekStart: Date) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        weekNotes[noteKey(weekStart)] = clean.isEmpty ? nil : text
        persist()
    }

    func completeIntro(firstExercise: String, place: TrainingPlace, unit: WeightUnit) {
        let clean = firstExercise.trimmingCharacters(in: .whitespacesAndNewlines)
        var updated = settings
        updated.unit = unit
        updated.barWeight = unit.defaultBar
        updated.usualPlace = place
        updated.hasFinishedIntro = true
        settings = updated
        ensureName(clean)
        pendingExercise = clean
        draft.place = place
        draft.date = Self.startOfDay(.now)
        persist()
    }

    func changeUnit(_ unit: WeightUnit) {
        guard settings.unit != unit else { return }
        var updated = settings
        updated.unit = unit
        if !unit.barOptions.contains(updated.barWeight) {
            updated.barWeight = unit.defaultBar
        }
        settings = updated
    }

    func eraseJournal() {
        sessions = []
        names = Self.builtInNames()
        weekNotes = [:]
        pendingExercise = ""
        settings.watchedExercise = ""
        draft = .blank(on: Self.startOfDay(.now), place: settings.usualPlace, spot: settings.usualSpot)
        persist()
    }

    private func rewriteLines(from old: String, to new: String) {
        let key = Self.key(old)
        for sessionIndex in sessions.indices {
            for lineIndex in sessions[sessionIndex].lines.indices where Self.key(sessions[sessionIndex].lines[lineIndex].exercise) == key {
                sessions[sessionIndex].lines[lineIndex].exercise = new
            }
        }
        for lineIndex in draft.lines.indices where Self.key(draft.lines[lineIndex].exercise) == key {
            draft.lines[lineIndex].exercise = new
        }
        if Self.key(settings.watchedExercise) == key {
            settings.watchedExercise = new
        }
    }

    private func noteKey(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    private func restore() {
        isRestoring = true
        defer { isRestoring = false }
        if let data = try? Data(contentsOf: fileURL),
           let archive = try? JSONDecoder().decode(JournalArchive.self, from: data) {
            sessions = archive.sessions
            names = archive.names
            settings = archive.settings
            draft = archive.draft
            weekNotes = archive.weekNotes
        } else {
            sessions = []
            names = Self.builtInNames()
            settings = JournalSettings()
            draft = .blank(on: Self.startOfDay(.now), place: .gym, spot: "")
        }
        SoundService.shared.isEnabled = settings.soundsOn
        let today = Self.startOfDay(.now)
        if draft.lines.isEmpty, Self.startOfDay(draft.date) < today {
            draft.date = today
        }
    }

    private func persist() {
        guard !isRestoring else { return }
        let archive = JournalArchive(sessions: sessions, names: names, settings: settings, draft: draft, weekNotes: weekNotes)
        guard let data = try? JSONEncoder().encode(archive) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private static func builtInNames() -> [ExerciseName] {
        ExerciseName.builtInTitles.map { ExerciseName(title: $0, isBuiltIn: true, isHidden: false) }
    }
}
