//
//  AttachedPictureFrameContentParsingOperationTest.swift
//
//  Created by Fabrizio Duroni on 02/03/2018.
//  2018 Fabrizio Duroni.
//

import Foundation
import Testing

@testable import ID3TagEditor

struct ID3AttachedPictureFrameContentParsingOperationTest {
    @Test func testSetTagAttachedPicturePng() async {
        let attachedPictureFrameContentParsingOperation = ID3AttachedPictureFrameContentParsingOperation(
                id3FrameConfiguration: ID3FrameConfiguration(),
                pictureTypeAdapter: MockPictureTypeAdapter()
        )

        await confirmation("attached picture") { parsed in
            attachedPictureFrameContentParsingOperation.parse(
                frame: Data([0x89, 0x50, 0x4E, 0x47, 0x11, 0x11]),
                version: .version3,
                completed: {(frameName, frame) in
                        #expect(frameName == .attachedPicture(.frontCover))
                        #expect((frame as? ID3FrameAttachedPicture)?.format == .png)
                        #expect(
                            (frame as? ID3FrameAttachedPicture)?.picture ==
                            Data([0x89, 0x50, 0x4E, 0x47, 0x11, 0x11])
                        )
                        #expect((frame as? ID3FrameAttachedPicture)?.type == .frontCover)
                        parsed()
            })
        }
    }

    @Test func testSetTagAttachedPictureJpg() async {
        let attachedPictureFrameContentParsingOperation = ID3AttachedPictureFrameContentParsingOperation(
                id3FrameConfiguration: ID3FrameConfiguration(),
                pictureTypeAdapter: MockPictureTypeAdapter()
        )

        await confirmation("attached picture") { parsed in
            attachedPictureFrameContentParsingOperation.parse(
                frame: Data([0xFF, 0xD8, 0xFF, 0xE0, 0x11, 0x11]),
                version: .version3,
                completed: {(frameName, frame) in
                    #expect(frameName == .attachedPicture(.frontCover))
                    #expect((frame as? ID3FrameAttachedPicture)?.format == .jpeg)
                    #expect(
                        (frame as? ID3FrameAttachedPicture)?.picture ==
                        Data([0xFF, 0xD8, 0xFF, 0xE0, 0x11, 0x11])
                    )
                    #expect((frame as? ID3FrameAttachedPicture)?.type == .frontCover)
                    parsed()
                })
        }
    }

    @Test func testJpegWithFirstSegmentDifferentFromJfif() {
        for firstSegment: UInt8 in [0xE1, 0xE2, 0xED, 0xEE, 0xDB, 0xFE] {
            let picture = Data([0xFF, 0xD8, 0xFF, firstSegment, 0x11, 0x11])

            #expect(
                parse(frame: Data([0x00, 0x03, 0x00]) + picture) ==
                [ID3FrameAttachedPicture(picture: picture, type: .frontCover, format: .jpeg)]
            )
        }
    }

    @Test func testJpegThatContainsOtherImages() {
        let picture = Data(
            [0xFF, 0xD8, 0xFF, 0xE1, 0x11] + [0xFF, 0xD8, 0xFF, 0xE0, 0x11] + [0x89, 0x50, 0x4E, 0x47, 0x11]
        )

        #expect(
            parse(frame: Data([0x00, 0x03, 0x00]) + picture) ==
            [ID3FrameAttachedPicture(picture: picture, type: .frontCover, format: .jpeg)]
        )
    }

    @Test func testPngThatContainsJpegMagicNumber() {
        let picture = Data([0x89, 0x50, 0x4E, 0x47, 0x11] + [0xFF, 0xD8, 0xFF, 0x11])

        #expect(
            parse(frame: Data([0x00, 0x03, 0x00]) + picture) ==
            [ID3FrameAttachedPicture(picture: picture, type: .frontCover, format: .png)]
        )
    }

    @Test func testFrameWithoutImage() {
        #expect(parse(frame: Data([0x00, 0x03, 0x00])).isEmpty)
        #expect(parse(frame: Data([0x00, 0x03, 0x00, 0xFF, 0xD8, 0xFF])).isEmpty)
        #expect(parse(frame: Data([0x00, 0x03, 0x00, 0xFF, 0xD8, 0xFF, 0x00, 0xE1])).isEmpty)
    }

    private func parse(frame: Data) -> [ID3FrameAttachedPicture] {
        let attachedPictureFrameContentParsingOperation = ID3AttachedPictureFrameContentParsingOperation(
            id3FrameConfiguration: ID3FrameConfiguration(),
            pictureTypeAdapter: MockPictureTypeAdapter()
        )
        var attachedPictures: [ID3FrameAttachedPicture] = []
        attachedPictureFrameContentParsingOperation.parse(frame: frame, version: .version3) { _, frame in
            if let attachedPicture = frame as? ID3FrameAttachedPicture {
                attachedPictures.append(attachedPicture)
            }
        }
        return attachedPictures
    }
}
