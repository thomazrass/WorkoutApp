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
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10, content: {
                ForEach(Array(days.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        ZStack {
                            if let idx = dateMarks[date], idx < markColours.count {
                                Circle()
                                    .fill(markColours[idx].opacity(0.35))
                                    .frame(width: 32, height: 32)
                            }
                            if calendar.isDate(date, inSameDayAs: selectedDate) {
                                Circle().stroke(Color.primary, lineWidth: 2)
                            }

                            Text("\(calendar.component(.day, from: date))")
                        }
                        .onTapGesture { cycleMark(for: date) }
                    }
                    
                    else {
                        // Empty cell for alignment
                        Spacer()
                        Spacer()
                    }

                }
            })
            .id(selectedDate) // Force refresh when `selectedDate` changes
            .padding()
            
        

            // Display selected workout dates
//            VStack(alignment: .leading) {
//                Text("Workout Dates:")
//                    .font(.headline)
//                    .padding(.top)
//
//                ForEach(workoutDates.sorted(), id: \.self) { date in
//                    Text(DateFormatter.localizedString(from: date, dateStyle: .medium, timeStyle: .none))
//                        .font(.footnote)
//                        .foregroundColor(.black)
//                }
//            }
//            .padding()
        }
        .background(Color.white)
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

#Preview {
    ContentView(
        path: .constant(NavigationPath()),
        logManager: WorkoutLogManager()
    )
}
