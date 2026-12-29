/// What a loop has begun and has not heard the outcome of. Each is numbered, so that the outcome of
/// one given up is told from the outcome of the one in its place.
struct Underway<Outcome: Sendable> {
  private let tell: @Sendable (Int, Outcome) -> Void
  private var begun = 0
  private var tasks: [Int: Task<Void, Never>] = [:]

  /// The loop is told each outcome by `tell`, with the number of what came to it.
  init(tell: @escaping @Sendable (Int, Outcome) -> Void) { self.tell = tell }

  /// Begins `work`, whose outcome is told once it has one: its number.
  mutating func begin(_ work: @escaping @Sendable () async -> Outcome?) -> Int {
    begun += 1
    let number = begun
    let tell = tell
    tasks[number] = spawn {
      if let outcome = await work() { tell(number, outcome) }
    }
    return number
  }

  /// Has `outcome` told once `milliseconds` have passed on `clock`: its number.
  mutating func after(_ milliseconds: Int, on clock: any Clock<Duration>, _ outcome: Outcome)
    -> Int
  {
    begin {
      do {
        try await sleepMilliseconds(milliseconds, on: clock)
        return outcome
      } catch { return nil }
    }
  }

  /// Whether the outcome told of `number` is still waited for, as that of one given up is not. It is
  /// waited for no more.
  mutating func ended(_ number: Int) -> Bool { tasks.removeValue(forKey: number) != nil }

  /// Waits no more for the outcome of `number`, and cancels it.
  mutating func giveUp(_ number: Int?) {
    if let number { tasks.removeValue(forKey: number)?.cancel() }
  }

  mutating func giveUpAll() {
    for task in tasks.values { task.cancel() }
    tasks.removeAll()
  }
}
