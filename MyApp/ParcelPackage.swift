//
//  ParcelPackage.swift
//  MyApp
//
//  Created by Advita Rao on 12/4/26.
//


import Foundation

// MARK: - Tracking Event

struct ParcelTrackingEvent: Identifiable, Codable {
    var id: UUID = UUID()
    var status: String
    var description: String
    var location: String?
    var timestamp: Date

    init(
        id: UUID = UUID(),
        status: String,
        description: String,
        location: String? = nil,
        timestamp: Date
    ) {
        self.id = id
        self.status = status
        self.description = description
        self.location = location
        self.timestamp = timestamp
    }
}

// MARK: - Parcel Package

struct ParcelPackage: Identifiable, Codable {
    var id: UUID = UUID()

    // Original package information
    var store: String
    var price: Double
    var date: Date
    var trackingNumber: String
    var status: String

    // Automated tracking information
    var carrier: String?
    var estimatedDelivery: Date?
    var trackingEvents: [ParcelTrackingEvent] = []
    var lastTrackingUpdate: Date?
    var trackingEnabled: Bool = false

    init(
        id: UUID = UUID(),
        store: String,
        price: Double,
        date: Date,
        trackingNumber: String,
        status: String,
        carrier: String? = nil,
        estimatedDelivery: Date? = nil,
        trackingEvents: [ParcelTrackingEvent] = [],
        lastTrackingUpdate: Date? = nil,
        trackingEnabled: Bool = false
    ) {
        self.id = id
        self.store = store
        self.price = price
        self.date = date
        self.trackingNumber = trackingNumber
        self.status = status
        self.carrier = carrier
        self.estimatedDelivery = estimatedDelivery
        self.trackingEvents = trackingEvents
        self.lastTrackingUpdate = lastTrackingUpdate
        self.trackingEnabled = trackingEnabled
    }

    // MARK: - Backward-Compatible Decoding

    enum CodingKeys: String, CodingKey {
        case id
        case store
        case price
        case date
        case trackingNumber
        case status
        case carrier
        case estimatedDelivery
        case trackingEvents
        case lastTrackingUpdate
        case trackingEnabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        id = try container.decode(
            UUID.self,
            forKey: .id
        )

        store = try container.decode(
            String.self,
            forKey: .store
        )

        price = try container.decode(
            Double.self,
            forKey: .price
        )

        date = try container.decode(
            Date.self,
            forKey: .date
        )

        trackingNumber = try container.decode(
            String.self,
            forKey: .trackingNumber
        )

        status = try container.decode(
            String.self,
            forKey: .status
        )

        carrier = try container.decodeIfPresent(
            String.self,
            forKey: .carrier
        )

        estimatedDelivery = try container.decodeIfPresent(
            Date.self,
            forKey: .estimatedDelivery
        )

        trackingEvents = try container.decodeIfPresent(
            [ParcelTrackingEvent].self,
            forKey: .trackingEvents
        ) ?? []

        lastTrackingUpdate = try container.decodeIfPresent(
            Date.self,
            forKey: .lastTrackingUpdate
        )

        trackingEnabled = try container.decodeIfPresent(
            Bool.self,
            forKey: .trackingEnabled
        ) ?? false
    }
}
