//
//  ID3TimestampCreator.swift
//
//  Created by Fabrizio Duroni on 28/07/2018.
//  2018 Fabrizio Duroni.
//

import Foundation

/**
 Creates the timestamp defined by the ID3 2.4 standard, a subset of ISO 8601 that can have a reduced precision:
 yyyy, yyyy-MM, yyyy-MM-dd, yyyy-MM-ddTHH, yyyy-MM-ddTHH:mm.
 */
class ID3TimestampCreator: TimestampCreator {
    func createFrom(recordingDateTime: RecordingDateTime) -> String? {
        guard let year = recordingDateTime.date?.year else {
            return nil
        }
        let otherComponents = [
            ("-", recordingDateTime.date?.month),
            ("-", recordingDateTime.date?.day),
            ("T", recordingDateTime.time?.hour),
            (":", recordingDateTime.time?.minute)
        ]
        var timestamp = String(format: "%04d", year)
        for (separator, component) in otherComponents {
            guard let validComponent = component else {
                break
            }
            timestamp += separator + String(format: "%02d", validComponent)
        }
        return timestamp
    }
}
