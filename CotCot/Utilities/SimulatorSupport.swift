import Foundation

enum SimulatorSupport {
    /// `true` quand l'app tourne dans le simulateur iOS.
    static var isRunningOnSimulator: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }
}
