//
//  ParcelPackage.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import Foundation

struct ParcelPackage: Identifiable, Codable {
    var id = UUID()
    var store: String
    var price: Double
    var date: Date
    var trackingNumber: String
    var status: String
}

