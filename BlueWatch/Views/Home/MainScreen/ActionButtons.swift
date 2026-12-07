//
//  ActionButtons.swift
//  BlueWatch
//
//  Created by Kabir Onkar on 11/7/26.
//

import SwiftUI

struct ActionButtons: View {
    @ObservedObject var bleManager = BLEManager.shared
    @State private var findingWatch = false
    @Environment(\.isPreview) var isPreview
    @State private var showAlert = false
    @State private var alertText=""
    var body: some View {
        ScrollView(.horizontal) {
            HStack {
                Button {
                    if findingWatch {
                        bleManager.send("Stop Find Watch")
                        findingWatch = false
                    } else {
                        bleManager.send("Find Watch")
                        findingWatch = true
                    }

                } label: {
                    HStack {
                        Image(
                            systemName: "applewatch.radiowaves.left.and.right"
                        )
                        Text(
                            findingWatch
                                ? "Stop Finding" : "Find Watch"
                        )

                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)

                }
                .disabled(!isPreview && !bleManager.isConnected)

                .buttonStyle(.borderedProminent)
                .tint(findingWatch ? .orange : .accent)
                .padding(.leading)

                Button {
                    DataSendManager.sendCurrentTime()
                    alertText="Successfully updated time!"
                    showAlert = true
                } label: {
                    HStack {
                        Image(systemName: "clock.fill")
                        Text("Update Time")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)

                }
                .tint(.accent)
                .disabled(!isPreview && !bleManager.isConnected)
                .buttonStyle(.borderedProminent)
                Button {
                    DataSendManager.sendCurrentLocation()
                    alertText="Successfully updated time!"
                    showAlert = true
                } label: {
                    HStack {
                        Image(systemName: "location.fill")
                        Text("Push Location")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)

                }
                .tint(.accent)

                .disabled(!isPreview && !bleManager.isConnected)
                .buttonStyle(.borderedProminent)
                
                Button {
                    DataSendManager.sendCurrentWeather()
                    alertText = WeatherManager.shared.rateLimitCleared()
                    ? "Successfully updated weather!"
                    : "Weather request ignored due to rate limit. Try again later."
                    showAlert = true
                } label: {
                    HStack {
                        Image(systemName: "cloud.sun.fill")
                        Text("Push Weather")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)

                }
                .disabled(!bleManager.isConnected && !isPreview)
                .buttonStyle(.borderedProminent)
                .padding(.trailing)
                .tint(.accent)


            }
        }
        .scrollIndicators(.hidden)
        .mask(
            HStack(spacing: 0) {
                LinearGradient(
                    colors: [.clear, .black],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 20)
                Rectangle().fill(.black)
                LinearGradient(
                    colors: [.black, .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 20)
            }
        )
        .ignoresSafeArea(edges: .leading)
        .alert(
            alertText,
            isPresented: $showAlert
        ) {
            // Default action button
            Button("OK", role: .cancel) {

            }
            .tint(.primary)

        }

    }
}

#Preview {
    ActionButtons()
}
