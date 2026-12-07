//
//  LocalData.swift
//  BlueWatch
//
//  Created by Kabir Onkar on 3/25/26.
//

import Combine
import Foundation
import SwiftUI

class ObservableData: ObservableObject {
    static let shared = ObservableData()
    @Published public var battery: String = "--"
    @Published public var hrvBaseline: Double? {
        didSet {
            print("OBSERVAGLEDATA: baseline set: \(hrvBaseline,default: "not there")" )
            LocalStorage.set(hrvBaseline ?? 0, forKey: "HRVBaseline")
       }
    }
        
    
    
    init(){
        hrvBaseline = LocalStorage.getNumber(forKey: "HRVBaseline")
    }
}
