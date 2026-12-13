import Cadova

/// Shared values for component previews: the standard socket for 22 mm stock with an
/// outer size of 27 mm and 0.2 mm clearance.
///
/// Previews have `package` access: every target in this package sees them, but they aren't
/// part of the library's public API.
package enum PreviewDefaults {
    package static let clearance = 0.2
    package static let socketDepth = 25.0
    package static let screw = SocketScrew.countersunk(.m3)

    package static var socket: SocketSpec {
        SocketSpec(stock: Stock(size: 22), wallRule: WallRule(.outerSize(27)))
    }

    package static var socketDimensions: SocketDimensions {
        socket.dimensions(clearance: clearance)
    }
}
