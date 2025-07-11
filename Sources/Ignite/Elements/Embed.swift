//
// Embed.swift
// Ignite
// https://www.github.com/twostraws/Ignite
// See LICENSE for license information.
//

import Foundation

/// Embeds a custom URL, such as YouTube or Vimeo.
public struct Embed: HTML, LazyLoadable {

    // Enough permissions for users to accomplish common
    // tasks safely.
    public static let defaultAllowPermissions = """
    accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share
    """

    /// Determines what kind of Spotify embed we have.
    public enum SpotifyContentType: String {
        /// Creates interactive item for a single Spotify track
        case track
        /// Creates interactive  item for a Spotify playlist
        case playlist
        /// Create interactive item for a Spotify artist
        case artist
        /// Creates interactive item for a Spotify album
        case album
        /// Creates interactive item for a Spotify podcast
        case show
        /// Creates interactive item for a Spotify episode
        case episode
    }

    /// The content and behavior of this HTML.
    public var body: some HTML { self }

    /// The standard set of control attributes for HTML elements.
    public var attributes = CoreAttributes()

    /// Whether this HTML belongs to the framework.
    public var isPrimitive: Bool { true }
    
    var items: HTMLCollection

    /// The URL we're embedding inside our page.
    let url: String

    private var iframeAttributes: CoreAttributes
        
    /// Creates a new `Embed` instance from the titl and URL provided.
    /// - Parameters:
    ///   - title: A title suitable for screenreaders.
    ///   - url: The URL to embed on your page.
    public init(title: String, url: URL, @HTMLBuilder items: () -> some HTML) {
        self.init(title: title, url: url.absoluteString, items: items)
    }

    /// Creates a new `Embed` instance from the title and URL provided.
    /// - Parameters:
    ///   - title: A title suitable for screen readers.
    ///   - url: The URL to embed on your page.
    public init(title: String, url: String, @HTMLBuilder items: () -> some HTML) {
        self.url = url
        self.items = HTMLCollection(items)
        // Populate IFrame attributes with values that all embeds
        // have in common. Embeds that require additional embeds (e.g. Bandcamp)
        // can add them after initialization.
        iframeAttributes = CoreAttributes()
        iframeAttributes.append(customAttributes:
            Attribute(name: "title", value: title),
            Attribute(name: "allow", value: Self.defaultAllowPermissions)
        )
    }

    /// Creates a new `Embed` instance from the title and Vimeo ID provided.
    /// - Parameters:
    ///   - vimeoID: The Vimeo ID to use.
    ///   - title: A title suitable for screen readers.
    public init(vimeoID: Int, title: String) {
        if let test = URL(string: "https://player.vimeo.com/video/\(vimeoID)") {
            self.init(title: title, url: test) {}
        } else {
            fatalError("Failed to create Vimeo URL from video ID: \(vimeoID).")
        }
    }

    /// Creates a new `Embed` instance from the title and YouTube ID provided.
    /// - Parameters:
    ///   - youTubeID: The YouTube ID to use.
    ///   - title: A title suitable for screen readers.
    public init(youTubeID: String, title: String) {
        if let test = URL(string: "https://www.youtube-nocookie.com/embed/\(youTubeID)") {
            self.init(title: title, url: test) {}
        } else {
            fatalError("Failed to create YouTube URL from video ID: \(youTubeID).")
        }
    }

    public init(bandcampID: String, bandcampPage: URL, albumArtist: String, albumTitle: String) {
        let embedURLString = """
        https://bandcamp.com/EmbeddedPlayer/album=\
        \(bandcampID)/size=large/bgcol=ffffff/linkcol=0687f5\
        /tracklist=false/artwork=small/transparent=true/
        """
        guard let test = URL(string: embedURLString) else {
            fatalError("Failed to create Bandcamp embed URL from Bandcamp ID: \(bandcampID)")
        }
        let title = "\(albumTitle) by \(albumArtist)"
        self.init(title: title, url: test) {
            Link(title, target: bandcampPage)
        }
        iframeAttributes.append(styles:
            .init(Property.border.rawValue, value: "0"),
            .init(Property.width.rawValue, value: "100%"),
            .init(Property.height.rawValue, value: "120px")
        )
        iframeAttributes.append(customAttributes: Attribute("seamless"))
    }

    public init(internetArchiveID: String, title: String) {
        guard let test = URL(string: "https://archive.org/embed/\(internetArchiveID)&amp;playlist=1") else {
            fatalError("Failed to create Internet Archive URL from ID: \(internetArchiveID).")
        }
        self.init(title: title, url: test) {}
        iframeAttributes.append(styles:
            .init(Property.border.rawValue, value: "0"),
            .init(Property.width.rawValue, value: "min(60vw, 400px)"),
            .init(Property.height.rawValue, value: "100%")
        )
        iframeAttributes.append(customAttributes: Attribute("allowfullscreen"))
    }

    /// Creates a new `Embed` instance from the title and Spotify ID provided.
    /// - Parameters:
    ///   - spotifyID: The Spotify ID to use.
    ///   - title: A title suitable for screen readers.
    ///   - type: The SpotifyContentType to use.
    ///   - theme: Either 0 or 1, each representing one of the two theme
    ///   options offered by Spotify, which can be found in the code they provide.
    public init(spotifyID: String, title: String, type: SpotifyContentType = .track, theme: Int = 0) {
        if let test = URL(
            string: "https://open.spotify.com/embed/\(type.rawValue)/\(spotifyID)?utm_source=generator&theme=\(theme)"
        ) {
            self.init(title: title, url: test) {}
        } else {
            fatalError("Failed to create Spotify URL from ID: \(spotifyID).")
        }
    }

    /// Renders this element using publishing context passed in.
    /// - Returns: The HTML for this element.
    public func markup() -> Markup {

        if attributes.classes.contains("ratio") == false {
            publishingContext.addWarning("""
            Embedding \(url) without an aspect ratio will cause it to appear very small. \
            It is recommended to use aspectRatio() so it can scale automatically.
            """)
        }
        
        return Section {
            IFrame(url: url) { items }
            .attributes(iframeAttributes)
        }
        .attributes(attributes)
        .markup()
    }
}

extension Embed {
    private struct IFrame: HTML, LazyLoadable {

        static let defaultPermissions = """
            accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share
            """
    
        /// The content and behavior of this HTML.
        var body: some HTML { self }

        /// The standard set of control attributes for HTML elements.
        var attributes = CoreAttributes()

        /// Whether this HTML belongs to the framework.
        var isPrimitive: Bool { true }

        /// The URL we're embedding inside the frame.
        var url: String
    
        /// The child elements contained in the stack.
        private var items: HTMLCollection

        /// Renders this element using publishing context passed in.
        /// - Returns: The HTML for this element.
        func markup() -> Markup {

            var fullAttributes = CoreAttributes()
            fullAttributes.append(customAttributes: Attribute(name: "src", value: url))
            fullAttributes.merge(attributes)

            let contentHTML = items.markupString()

            return Markup(
                "<iframe\(fullAttributes)>\(contentHTML)</iframe>"
            )
        }

        init(
            url: String,
            @HTMLBuilder items: () -> some HTML
        ) {
            self.url = url
            self.items = HTMLCollection(items)
        }
    }
}
