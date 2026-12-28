//
//  ID3RecordingDateTimeFrameCreator.swift
//
//  Created by Fabrizio Duroni on 28/07/2018.
//  2018 Fabrizio Duroni.
//

import Foundation

class ID3RecordingDateTimeFrameCreator: ID3FrameCreator {
    private let timestampCreator: TimestampCreator
    private let frameCreator: FrameFromStringContentCreator

    init(frameCreator: FrameFromStringContentCreator,
         timestampCreator: TimestampCreator) {
        self.timestampCreator = timestampCreator
        self.frameCreator = frameCreator
    }

    func createFrames(id3Tag: ID3Tag) -> [UInt8] {
        if let recordingDateTimeFrame = id3Tag.frames[.recordingDateTime] as? ID3FrameRecordingDateTime,
           let timestamp = timestampCreator.createFrom(
               recordingDateTime: recordingDateTimeFrame.recordingDateTime
           ) {
            return frameCreator.createFrame(
                frameType: .recordingDateTime,
                version: id3Tag.properties.version,
                content: timestamp
            )
        }
        return []
    }
}
