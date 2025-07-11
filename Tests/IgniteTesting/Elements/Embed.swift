//
//  Embed.swift
//  Ignite
//  https://www.github.com/twostraws/Ignite
//  See LICENSE for license information.
//

import Foundation
import Testing

@testable import Ignite

/// Tests for the `Embed` element.
@Suite("Embed Tests")
@MainActor
class EmbedTests: IgniteTestSuite {
    @Test("Basic Embed")
    func basicEmbed() async throws {
        let element = Embed(youTubeID: "dQw4w9WgXcQ", title: "There was only ever going to be one video used here.")
        let output = element.markupString()

        let expected = """
        <div><iframe src="https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ" \
        title="There was only ever going to be one video used here." \
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; \
        gyroscope; picture-in-picture; web-share"></iframe></div>
        """
        
        #expect(output == expected)
    }
    
    @Test("Bandcamp Embed")
    func bandcampEmbed() async throws {
        let element = Embed(bandcampID: "2846656973", bandcampPage: URL(string: "https://mysteryfix.com/album/life-to-life")!, albumArtist: "Mystery Fix", albumTitle: "Life to Life")
        let output = element.markupString()
        
        let expected = """
        <div><iframe \
        src="https://bandcamp.com/EmbeddedPlayer/album=2846656973/size=large/bgcol=ffffff/linkcol=0687f5/tracklist=false/artwork=small/transparent=true/" \
        title="Life to Life by Mystery Fix" \
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; \
        gyroscope; picture-in-picture; web-share" \
        seamless \
        style="border: 0; width: 100%; height: 120px"><a href="https://mysteryfix.com/album/life-to-life">Life to Life by Mystery Fix</a></iframe></div>
        """
        
        #expect(output == expected)
    }
    
    @Test("Internet Archive Embed")
    func internetArchiveEmbed() async throws {
        let element = Embed(internetArchiveID: "Difski_TheNewImprovedMoon", title: "The New Improved Moon by Difski")
        let output = element.markupString()
        
        let expected = """
        <div><iframe src="https://archive.org/embed/Difski_TheNewImprovedMoon&amp;playlist=1" \
        title="The New Improved Moon by Difski" \
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; \
        picture-in-picture; web-share" \
        allowfullscreen \
        style="border: 0; width: min(60vw, 400px); height: 100%"></iframe></div>
        """
        
        #expect(output == expected)
    }
}
