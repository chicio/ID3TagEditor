//
//  ID3AttachedPictureFrameContentParsingOperation.swift
//
//  Created by Fabrizio Duroni on 26/02/2018.
//  2018 Fabrizio Duroni.
//

import Foundation

class ID3AttachedPictureFrameContentParsingOperation: FrameContentParsingOperation {
    /**
     The fourth byte of a jpeg is not part of its magic number: it depends on the first segment of the image (0xE0 for
     JFIF, 0xE1 for Exif, 0xFE for a comment...).
     */
    private let jpegMagicNumber: Data = Data([0xFF, 0xD8, 0xFF])
    private let pngMagicNumber: Data =  Data([0x89, 0x50, 0x4E, 0x47])
    private let id3FrameConfiguration: ID3FrameConfiguration
    private let pictureTypeAdapter: PictureTypeAdapter

    init(id3FrameConfiguration: ID3FrameConfiguration, pictureTypeAdapter: PictureTypeAdapter) {
        self.id3FrameConfiguration = id3FrameConfiguration
        self.pictureTypeAdapter = pictureTypeAdapter
    }

    func parse(frame: Data, version: ID3Version, completed: (FrameName, ID3Frame) -> Void) {
        guard let image = findImageIn(frame: frame) else {
            return
        }
        let pictureType = pictureTypeAdapter.adapt(frame: frame, format: image.format, version: version)
        let attachedPictureFrame = ID3FrameAttachedPicture(
            picture: frame.subdata(in: image.position..<frame.count),
            type: pictureType,
            format: image.format
        )
        completed(.attachedPicture(pictureType), attachedPictureFrame)
    }

    /**
     The image starts at the first magic number of the frame. The other ones are part of the image data.
     */
    private func findImageIn(frame: Data) -> (position: Data.Index, format: ID3PictureFormat)? {
        let jpegPosition = findJpegPositionIn(frame: frame)
        let pngPosition = frame.range(of: pngMagicNumber)?.lowerBound
        if let jpegPosition = jpegPosition, jpegPosition < pngPosition ?? frame.endIndex {
            return (position: jpegPosition, format: .jpeg)
        }
        return pngPosition.map { (position: $0, format: .png) }
    }

    /**
     The magic number of a jpeg is always followed by the type of the first segment, that is never 0x00. That value
     means that the image has been changed by the unsynchronisation scheme, that is not supported.
     */
    private func findJpegPositionIn(frame: Data) -> Data.Index? {
        guard let magicNumberRange = frame.range(of: jpegMagicNumber),
              magicNumberRange.upperBound < frame.endIndex,
              frame[magicNumberRange.upperBound] != 0x00 else {
            return nil
        }
        return magicNumberRange.lowerBound
    }
}
