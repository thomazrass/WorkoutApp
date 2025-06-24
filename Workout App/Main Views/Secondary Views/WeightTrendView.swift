import SwiftUI
import Charts          // ← add to target & import
import Foundation

struct WeightTrendChart: View {
    @ObservedObject var logManager: WorkoutLogManager
    var filter: String? = nil

    // Convert sessions → (date, total) pairs
    private var points: [Point] {
            logManager.sessions
                .filter { session in
                    guard let wanted = filter else { return true }
                    return session.type.caseInsensitiveCompare(wanted) == .orderedSame
                }
                .sorted { $0.date < $1.date }
                .map { session in
                    Point(date: session.date,
                          total: session.total_weight ?? 0)
                }
        }

    var body: some View {
        Chart(points) { p in
            if points.count > 1 {
                LineMark(
                    x: .value("Date",  p.date),
                    y: .value("Total", p.total)
                )
            }
            PointMark(
                x: .value("Date",  p.date),
                y: .value("Total", p.total)
            )
            .symbolSize(30)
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
            AxisMarks(values: .stride(by: .day, count: 1)) { v in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month().day(), centered: true)
            }
        }
        .chartYAxis {
            AxisMarks() { v in
                AxisGridLine()
                AxisValueLabel(
                    format: FloatingPointFormatStyle<Double>()
                        .precision(.fractionLength(0))
                )            }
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


#Preview {
    ContentView(
        path: .constant(NavigationPath()),
        logManager: WorkoutLogManager()
    )
}
