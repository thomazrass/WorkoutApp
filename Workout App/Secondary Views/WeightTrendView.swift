import SwiftUI
import Charts          // ← add to target & import
import Foundation

struct WeightTrendChart: View {
    @ObservedObject var logManager: WorkoutLogManager
    var showFullHistory: Bool
    var filter: String? = nil

    // Convert sessions → (date, total) pairs
    private var points: [Point] {
        let allPoints = logManager.sessions
            .filter { session in
                guard let wanted = filter else { return true }
                return session.type.caseInsensitiveCompare(wanted) == .orderedSame
            }
            .sorted { $0.date < $1.date }
            .map { session in
                Point(date: session.date, total: session.total_weight ?? 0)
            }

        if showFullHistory {
            return allPoints
        } else {
            let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
            return allPoints.filter { $0.date >= thirtyDaysAgo }
        }
    }

    var body: some View {
        Chart(points) { p in
            if points.count > 1 {
                LineMark(
                    x: .value("Date",  p.date),
                    y: .value("Total", p.total)
                )
                .foregroundStyle(Color(red: 0.6, green: 0.0, blue: 0.1))
            }
            PointMark(
                x: .value("Date",  p.date),
                y: .value("Total", p.total)
            )
            .symbolSize(30)
            .foregroundStyle(Color.black)

        }
        .chartXAxisLabel(position: .bottom, alignment: .center) {
                    Text("Date")
                        .foregroundColor(.white)
        }
        .chartYAxisLabel(position: .leading, alignment: .center) {
            Text("Weight (lb)")
                .foregroundColor(.white)
        }
        .chartXAxis {
            if showFullHistory {
                AxisMarks(values: .stride(by: .day, count: 7)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let date = value.as(Date.self) {
                            Text(date, format: .dateTime.month().day())
                                .frame(width: 30) // optional: keep spacing tight
                        }
                    }
                }
            } else {
                AxisMarks(values: .automatic(desiredCount: 5)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day(), centered: true)
                }
            }
        }

        .chartYAxis {
            AxisMarks(position: .trailing) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let number = value.as(Double.self) {
                        if number >= 10_000 {
                            let formatted = scientificFormatter.string(from: NSNumber(value: number)) ?? "\(number)"
                            Text(formatted)
                        } else {
                            Text(String(Int(number)))
                        }
                    }
                }
            }
        }




        .frame(height: 250)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding()
    }

    // tiny helper struct
    private struct Point: Identifiable {
        var id = UUID()
        let date: Date
        let total: Double
    }
}

private var scientificFormatter: NumberFormatter {
    let formatter = NumberFormatter()
    formatter.numberStyle = .scientific
    formatter.positiveFormat = "0.#E0"
    formatter.exponentSymbol = "e"
    return formatter
}


#Preview {
    ContentView(
        path: .constant(NavigationPath()),
        logManager: WorkoutLogManager()
    )
}
