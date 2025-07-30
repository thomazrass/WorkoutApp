import SwiftUI

struct CustomCalendarView: View {
    @Binding var workoutDates: Set<Date>
    @Binding var selectedDate: Date
    @State private var dateMarks: [Date : Int] = [:]

    private let calendar = Calendar.current
    private let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy" // Display month and year
        return formatter
    }()
    
    private let markColours: [Color] = [
        .red,    // 0
        .blue,   // 1
        .green,  // 2
        .yellow, // 3
        .orange  // 4   (tap again → remove)
    ]

    var body: some View {
        VStack {
            // Header with navigation for months
            HStack {
                Button(action: {
                    selectedDate = moveToPreviousMonth(selectedDate)
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.blue)
                }

                Spacer()

                Text(formatter.string(from: selectedDate))
                    .font(.title)
                    .bold()

                Spacer()

                Button(action: {
                    selectedDate = moveToNextMonth(selectedDate)
                }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.blue)
                }
            }
            .padding()

            // Weekday headers
            HStack {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { day in
                    Text(day)
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 5)

            // Days grid
            let days = makeDaysForMonth(selectedDate)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                ForEach(Array(days.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        ZStack {
                            if let idx = dateMarks[date], idx < markColours.count {
                                Circle()
                                    .fill(markColours[idx].opacity(0.35))
                                    .frame(width: 32, height: 32)
                            }

                            Circle()
                                .stroke(Color.primary.opacity(calendar.isDate(date, inSameDayAs: selectedDate) ? 1 : 0), lineWidth: 2)
                                .frame(width: 32, height: 32)

                            Text("\(calendar.component(.day, from: date))")
                        }
                        .frame(width: 36, height: 36) // Ensures uniform cell size
                        .onTapGesture { cycleMark(for: date) }
                    } else {
                        Spacer().frame(width: 36, height: 36) // Same size as other cells
                    }
                }
            }
            .frame(height: 6 * 40) // Fix height for 6 rows to eliminate layout jumping

            .id(selectedDate) // Force refresh when `selectedDate` changes
            .padding()
        }
        .onAppear {
            dateMarks = UserDefaults.loadDateMarks()
            workoutDates = Set(dateMarks.keys)
        }
        .background(Color.white.opacity(0.7))
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 3)
        .padding()
    }

    // Move to the previous month
    private func moveToPreviousMonth(_ date: Date) -> Date {
        guard let newDate = calendar.date(byAdding: .month, value: -1, to: date) else {
            return date
        }
        return newDate
    }
    
    private func cycleMark(for date: Date) {
        // normalise to midnight so dictionary keys are stable
        let key = calendar.startOfDay(for: date)

        if let current = dateMarks[key] {
            let next = current + 1
            if next < markColours.count {
                dateMarks[key] = next        // advance colour
            } else {
                dateMarks.removeValue(forKey: key) // finished → clear
            }
        } else {
            dateMarks[key] = 0               // first tap → red
        }
        
        selectedDate = date                 // keep existing behaviour
        
        workoutDates = Set(dateMarks.keys)
        UserDefaults.saveDateMarks(dateMarks)
    }


    // Move to the next month
    private func moveToNextMonth(_ date: Date) -> Date {
        guard let newDate = calendar.date(byAdding: .month, value: 1, to: date) else {
            return date
        }
        return newDate
    }

    // Generate days for the current month, including placeholders for alignment
    private func makeDaysForMonth(_ date: Date) -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: date) else {
            return []
        }

        let firstDayOfMonth = monthInterval.start

        // Generate valid dates in the current month
        let daysInMonthRange = calendar.range(of: .day, in: .month, for: firstDayOfMonth) ?? 1..<31
        let days = daysInMonthRange.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth)
        }

        // Add placeholders for alignment (empty cells at the start of the grid)
        let weekday = calendar.component(.weekday, from: firstDayOfMonth) - 1 // Adjust to 0-indexed
        let placeholders = Array(repeating: nil as Date?, count: weekday)

        return placeholders + days
    }

    // Toggle a date in the workoutDates set
    private func toggleDate(_ date: Date) {
        if workoutDates.contains(date) {
            workoutDates.remove(date)
        } else {
            workoutDates.insert(date)
        }
        selectedDate = date
    }

    // Helper function to check if two dates are the same day
    private func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        calendar.isDate(date1, inSameDayAs: date2)
    }
    
}

extension UserDefaults {
    static let markKey = "dateMarks"

    static func saveDateMarks(_ marks: [Date: Int]) {
        let isoFormatter = ISO8601DateFormatter()
        let stringDict = Dictionary(uniqueKeysWithValues:
            marks.map { (isoFormatter.string(from: $0.key), $0.value) }
        )
        UserDefaults.standard.set(stringDict, forKey: markKey)
    }

    static func loadDateMarks() -> [Date: Int] {
        let isoFormatter = ISO8601DateFormatter()
        guard let raw = UserDefaults.standard.dictionary(forKey: markKey) as? [String: Int] else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues:
            raw.compactMap { (key, value) in
                if let date = isoFormatter.date(from: key) {
                    return (date, value)
                }
                return nil
            }
        )
    }
}

#Preview {
    ContentView(
        path: .constant(NavigationPath()),
        logManager: WorkoutLogManager()
    )
}
