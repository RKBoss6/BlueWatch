//
//  ExpandedMetricView.swift
//  BlueWatch
//
//  Created by Kabir Onkar on 7/24/26.
//

import SwiftUI
import SwiftData
import StoreKit

struct ExpandedMetricView: View {
    let title: String
    let dataType: DataType
    @Environment(\.openURL) private var openURL
    @ObservedObject var settings = Settings.shared
    @Environment(\.requestReview) var requestReview
    let color:Color
    @Query private var filteredPoints: [DataPoint]
    @State private var selectedDay = Date()
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    private var dayRange: ClosedRange<Date> {
        let start = calendar.startOfDay(for: selectedDay)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86400)
        return start...end
    }
    
    private var displayDate: String {
        selectedDay.formatted(.dateTime.month(.abbreviated).day().year())
    }
    
    
    
    func getURLOfType(type:DataType) -> String {
        var url = "x-apple-health://SampleType/HKQuantityTypeIdentifier"
        switch type{
        case .hrv :
            if #available(iOS 27.0, *) {
                url += "HeartRateVariabilityRMSSD"
            }else{
                url += "HeartRateVariabilitySDNN"
            }
        case .heartRate :
            url += "HeartRate"
        case .steps :
            url += "StepCount"
        case .activeCalories :
            url += "ActiveEnergyBurned"
        case .restingCalories :
            url += "BasalEnergyBurned"
        
        default:
            return ""
        }
        return url
    }
    
    private var chartData: [ChartData] {
        if dataType == .test {
            return mockData(for: selectedDay)
        }
        
        let range = dayRange
        return filteredPoints
            .filter { range.contains($0.timestamp) }
            .map { ChartData(x: $0.timestamp, y: $0.value) }
    }
    
    init(title: String, dataType: DataType, color:Color) {
        self.title = title
        self.dataType = dataType
        self.color = color
        let typeRawValue = dataType.rawValue
        let predicate = #Predicate<DataPoint> { point in
            point.rawType == typeRawValue
        }
        
        _filteredPoints = Query(filter: predicate, sort: \DataPoint.timestamp)
    }
    
    var body: some View {
        VStack{
            Spacer()
            Spacer()
            DataChart(dataType:dataType,color: color,isThumbnail: false, showAverage:settings.showGraphAverages,date:selectedDay)
//            LineChartView(
//                data: chartData,
//                color: color,
//                isTimewise: true,
//                unitSuffix: Utils.unitSuffix(dataType: dataType),
//                interactive: true,
//                xDomain: dayRange,
//                height:500,
//                showPoints:true,
//                showAverage:true
//            )
            

            HStack{
                Spacer()
                Button(action: {
                    moveDay(by: -1)
                }) {
                    Image(systemName: "arrowshape.left.fill")
                        .font(.title) // Changes icon size
                        .tint(color) // Changes icon color
                }
                Spacer()
                ChooseMetricDateView(selected:$selectedDay)
                Spacer()
                Button(action: {
                    moveDay(by: 1)
                }) {
                    Image(systemName: "arrowshape.right.fill")
                        .font(.title) // Changes icon size
                        .tint(color)
                }
                .disabled(calendar.isDateInToday(selectedDay))
                .opacity(calendar.isDateInToday(selectedDay) ? 0.4 : 1)
                Spacer()
            }
            
            HStack{
                if(dataType != .battery){
                    Button{
                        if let url = URL(string: getURLOfType(type: dataType)) {
                            openURL(url)
                        }
                    }label:{
                        Text("View in Health")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(color.opacity(0.7))
                    .padding(.horizontal,6)
                    
                }
                Button{
                    moveDay(by: calendar.dateComponents([.day], from: selectedDay, to: Date.now).day ?? 0)
                }label:{
                    Text("Today")
                }
                .buttonStyle(.borderedProminent)
                .disabled(calendar.isDate(Date.now, inSameDayAs: selectedDay))
                .tint(color.opacity(0.7))
                .padding(.horizontal,6)
                
                

            }
            
            .padding()
            Text("Do not rely on this data for any medical purposes or diagnoses. Data is not validated and may not be accurate.")
                .padding()
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }.appBackground()
            .navigationTitle(title)
            .onAppear {
                AppMetricManager.shared.hasBeenInExpandedMetricView=true
                AppMetricManager.shared.increaseExpandedMetricViewOpens()
            }
        
    }
    
    private func moveDay(by value: Int) {
        guard let newDay = calendar.date(byAdding: .day, value: value, to: selectedDay) else {
            return
        }
        
        selectedDay = min(newDay, Date())
    }
    
    private func mockData(for day: Date) -> [ChartData] {
        let start = calendar.startOfDay(for: day)
        return [
            ChartData(x: start.addingTimeInterval(60 * 60), y: 58),
            ChartData(x: start.addingTimeInterval(4 * 60 * 60), y: 55),
            ChartData(x: start.addingTimeInterval(7 * 60 * 60), y: 74),
            ChartData(x: start.addingTimeInterval(10 * 60 * 60), y: 135),
            ChartData(x: start.addingTimeInterval(11 * 60 * 60), y: 162),
            ChartData(x: start.addingTimeInterval(13 * 60 * 60), y: 95),
            ChartData(x: start.addingTimeInterval(16 * 60 * 60), y: 70),
            ChartData(x: start.addingTimeInterval(19 * 60 * 60), y: 104),
            ChartData(x: start.addingTimeInterval(22 * 60 * 60), y: 67),
            ChartData(x: start.addingTimeInterval(23 * 60 * 60), y: 63)
        ]
    }
    
    struct ChooseMetricDateView:View{
        @Binding var selected:Date
        var body:some View{
            DatePicker(
                   "",
                   selection: $selected,
                   displayedComponents: [.date]
               )
            .labelsHidden()
        }
    }
}


#Preview {
    ExpandedMetricView(title: "HRV", dataType: .hrv, color:.graphPink)
}
