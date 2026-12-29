//
//  ID3RecordingTimeFrameParsingOperationTest.swift
//
//  Created by Fabrizio Duroni on 02/03/2018.
//  2018 Fabrizio Duroni.
//

import Foundation
import Testing

@testable import ID3TagEditor

struct ID3RecordingTimeFrameContentParsingOperationTest {
    @Test func testframeContentValidTimestamp() async {
        let recordingTimeParsingOperation = ID3RecordingTimeFrameContentParsingOperation(
            stringContentParser: ID3FrameStringContentParserFactory.make()
        )

        await confirmation("recording time") { recordingTime in
            recordingTimeParsingOperation.parse(frame: frameV4utf8Valid(),
                                                version: .version4,
                                                completed: {(frameName, frame) in
                #expect(frameName == .recordingDateTime)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.day == 27)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.month == 7)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.year == 2018)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.time?.hour == 11)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.time?.minute == 35)
                recordingTime()
            })
        }
    }

    @Test func testframeContentWithYearInsteadOfTimestamp() async {
        let recordingTimeParsingOperation = ID3RecordingTimeFrameContentParsingOperation(
            stringContentParser: ID3FrameStringContentParserFactory.make()
        )

        await confirmation("recording time") { recordingTime in
            recordingTimeParsingOperation.parse(frame: frameV4utf8Invalid(),
                                                version: .version4,
                                                completed: {(frameName, frame) in
                #expect(frameName == .recordingDateTime)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.day == nil)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.month == nil)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.date?.year == 2016)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.time?.hour == nil)
                #expect((frame as? ID3FrameRecordingDateTime)?.recordingDateTime.time?.minute == nil)
                recordingTime()
            })
        }
    }

    @Test func testFrameContentWithTimestampOfTheStandard() {
        #expect(parse("2018") == [2018, nil, nil, nil, nil])
        #expect(parse("2018-07") == [2018, 7, nil, nil, nil])
        #expect(parse("2018-07-28") == [2018, 7, 28, nil, nil])
        #expect(parse("2018-07-28T12") == [2018, 7, 28, 12, nil])
        #expect(parse("2018-07-28T12:35") == [2018, 7, 28, 12, 35])
        #expect(parse("2018-07-28T12:35:41") == [2018, 7, 28, 12, 35])
    }

    @Test func testFrameContentWithInvalidTimestamp() {
        #expect(parse("2018-00-00") == [2018, nil, nil, nil, nil])
        #expect(parse("2018-07-28 25:61") == [2018, 7, 28, nil, nil])
        #expect(parse("28-07-2018") == [nil, nil, nil, nil, nil])
        #expect(parse("unknown") == [nil, nil, nil, nil, nil])
    }

    private func parse(_ content: String) -> [Int?] {
        let recordingTimeParsingOperation = ID3RecordingTimeFrameContentParsingOperation(
            stringContentParser: ID3FrameStringContentParserFactory.make()
        )
        let contentSize = UInt8(content.utf8.count + 1)
        let frame = Data(
            [UInt8]("TDRC".utf8) + [0x00, 0x00, 0x00, contentSize, 0x00, 0x00] +
                [0x03] + [UInt8](content.utf8)
        )
        var recordingDateTime: RecordingDateTime?
        recordingTimeParsingOperation.parse(frame: frame, version: .version4) { _, frame in
            recordingDateTime = (frame as? ID3FrameRecordingDateTime)?.recordingDateTime
        }
        return [
            recordingDateTime?.date?.year,
            recordingDateTime?.date?.month,
            recordingDateTime?.date?.day,
            recordingDateTime?.time?.hour,
            recordingDateTime?.time?.minute
        ]
    }

    private func frameV4utf8Valid() -> Data {
        return Data(
            [UInt8]("TALB".utf8) + [0x00, 0x00, 0x00, 0x0D, 0x00, 0x00] +
                [0x03] + [UInt8]("1532691310".utf8)
        )
    }

    private func frameV4utf8Invalid() -> Data {
        return Data(
            [UInt8]("TALB".utf8) + [0x00, 0x00, 0x00, 0x0D, 0x00, 0x00] +
                [0x03] + [UInt8]("2016".utf8)
        )
    }
}
