//
//  ID3RecordingTimeFrameContentParsingOperation.swift
//
//  Created by Fabrizio Duroni on 27/07/2018.
//  2018 Fabrizio Duroni.
//

import Foundation

class ID3RecordingTimeFrameContentParsingOperation: FrameContentParsingOperation {
    private let stringContentParser: ID3FrameStringContentParser

    init(stringContentParser: ID3FrameStringContentParser) {
        self.stringContentParser = stringContentParser
    }

    func parse(frame: Data, version: ID3Version, completed: (FrameName, ID3Frame) -> Void) {
        if let frameContent = stringContentParser.parse(frame: frame, version: version) {
            parse(content: frameContent, completed: completed)
        }
    }

    private func parse(content: String, completed: (FrameName, ID3Frame) -> Void) {
        let recordingDateTime = parseSecondsSince1970(content: content) ?? parseTimestamp(content: content)
        completed(.recordingDateTime, ID3FrameRecordingDateTime(recordingDateTime: recordingDateTime))
    }

    /**
     ID3TagEditor 6.0.0 and the previous versions saved the number of seconds since 1970 in this frame. This is not a
     valid value for the ID3 standard, but we still read it to support the files saved with those versions.
     */
    private func parseSecondsSince1970(content: String) -> RecordingDateTime? {
        guard let seconds = Double(content), seconds > 9999 else {
            return nil
        }
        let date = Date(timeIntervalSince1970: seconds)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return RecordingDateTime(
            date: RecordingDate(
                day: calendar.component(.day, from: date),
                month: calendar.component(.month, from: date),
                year: calendar.component(.year, from: date)
            ),
            time: RecordingTime(
                hour: calendar.component(.hour, from: date),
                minute: calendar.component(.minute, from: date)
            )
        )
    }

    /**
     The timestamp defined by the ID3 2.4 standard is a subset of ISO 8601 that can have a reduced precision: yyyy,
     yyyy-MM, yyyy-MM-dd, yyyy-MM-ddTHH, yyyy-MM-ddTHH:mm and yyyy-MM-ddTHH:mm:ss. A component is valid only if all the
     previous ones are valid.
     */
    private func parseTimestamp(content: String) -> RecordingDateTime {
        let components = content.split(whereSeparator: { "-T: ".contains($0) })
        guard let year = components.first, year.count == 4, Int(year) != nil else {
            return RecordingDateTime(
                date: RecordingDate(day: nil, month: nil, year: Int(content)),
                time: RecordingTime(hour: nil, minute: nil)
            )
        }
        var values: [Int] = []
        for (component, validRange) in zip(components.dropFirst(), [1...12, 1...31, 0...23, 0...59]) {
            guard let value = Int(component), validRange.contains(value) else {
                break
            }
            values.append(value)
        }
        let valueAt = { (index: Int) in index < values.count ? values[index] : nil }
        return RecordingDateTime(
            date: RecordingDate(day: valueAt(1), month: valueAt(0), year: Int(year)),
            time: RecordingTime(hour: valueAt(2), minute: valueAt(3))
        )
    }
}
