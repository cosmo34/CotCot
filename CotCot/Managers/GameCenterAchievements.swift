import GameKit
import Foundation

enum GameCenterAchievements {
    static let firstWin = "cotcot.achievement.first_win"
    static let tenWins = "cotcot.achievement.ten_wins"
    static let firstTrophy = "cotcot.achievement.first_trophy"
    static let allWorlds = "cotcot.achievement.all_worlds"
    static let collectFiveChickens = "cotcot.achievement.five_chickens"
    static let goldenChicken = "cotcot.achievement.golden_chicken"
    static let multiplayerWin = "cotcot.achievement.multiplayer_win"
    static let useWormTen = "cotcot.achievement.worm_master"
    static let perfectRace = "cotcot.achievement.perfect_race"

    static let allIDs: [String] = [
        firstWin, tenWins, firstTrophy, allWorlds,
        collectFiveChickens, goldenChicken, multiplayerWin,
        useWormTen, perfectRace
    ]

    @MainActor
    static func report(progress: PlayerProgress, result: RaceResult?) {
        guard GKLocalPlayer.local.isAuthenticated, !SimulatorSupport.isRunningOnSimulator else { return }
        var toReport: [GKAchievement] = []

        if progress.totalWins >= 1 {
            toReport.append(achievement(firstWin, percent: 100))
        }
        if progress.totalWins >= 10 {
            toReport.append(achievement(tenWins, percent: 100))
        }
        if !progress.earnedTrophyIDs.isEmpty {
            toReport.append(achievement(firstTrophy, percent: 100))
        }
        if progress.unlockedWorldIDs.count >= 4 {
            toReport.append(achievement(allWorlds, percent: 100))
        }
        let unlockedCount = progress.ownedChickens.filter(\.isUnlocked).count
        if unlockedCount >= 5 {
            toReport.append(achievement(collectFiveChickens, percent: Double(unlockedCount) / 6 * 100))
        }
        if progress.ownedChickens.contains(where: { $0.chickenID == "golden" && $0.isUnlocked }) {
            toReport.append(achievement(goldenChicken, percent: 100))
        }
        if progress.wormsUsed >= 10 {
            toReport.append(achievement(useWormTen, percent: 100))
        }
        if let result, result.mode == .multiplayer, result.isWin {
            toReport.append(achievement(multiplayerWin, percent: 100))
        }
        if let result, result.isWin, result.position == 1, result.finishTime < 60 {
            toReport.append(achievement(perfectRace, percent: 100))
        }

        guard !toReport.isEmpty else { return }
        GKAchievement.report(toReport)
    }

    private static func achievement(_ id: String, percent: Double) -> GKAchievement {
        let a = GKAchievement(identifier: id)
        a.percentComplete = min(100, percent)
        a.showsCompletionBanner = true
        return a
    }
}
