import Product_Macro
internal import Unicode_Normalization

extension IETF.RFC.`3454` {

    @Memberwise
    @frozen public struct Profile: Hashable {

        public let mappings: [Mapping]

        public let normalized: Bool

        public let prohibited: [IETF.RFC.`3454`.Table]

        public let bidirectional: Bool

        public let unassigned: IETF.RFC.`3454`.Table
    }
}

extension IETF.RFC.`3454`.Profile {

    public func prepare(_ string: String, as strings: Strings) throws(IETF.RFC.`3454`.Error) -> String {
        if let prepared = try prepareASCII(string, as: strings) { return prepared }
        let mapped = try map(string, as: strings)
        let output = normalized ? normalize(mapped) : mapped
        try admit(output, as: strings)
        if bidirectional { try Self.check(output) }
        var view = String.UnicodeScalarView()
        view.reserveCapacity(output.reduce(0) { $0 &+ $1.utf8.count })
        for scalar in output { view.append(scalar) }
        return String(view)
    }

    func prepareASCII(_ string: String, as strings: Strings) throws(IETF.RFC.`3454`.Error) -> String? {
        var view = String.UnicodeScalarView()
        view.reserveCapacity(string.utf8.count)
        for byte in string.utf8 {
            guard byte < 0x80 else { return nil }
            let scalar = Unicode.Scalar(byte)
            if strings == .stored, unassigned.contains(scalar) { throw .unassigned(scalar) }
            append(scalar, to: &view)
        }
        let output = String(view)
        guard output.utf8.allSatisfy({ $0 < 0x80 }) else { return nil }
        try admit(output.utf8.lazy.map(Unicode.Scalar.init), as: strings)
        return output
    }

    func normalize(_ scalars: [Unicode.Scalar]) -> [Unicode.Scalar] {
        var output: [Unicode.Scalar] = []
        output.reserveCapacity(scalars.count)
        var start = scalars.startIndex
        for index in scalars.indices where unassigned.contains(scalars[index]) {
            output.append(contentsOf: Unicode.Normalization.Form.kc.normalize(scalars[start..<index]))
            output.append(scalars[index])
            start = index &+ 1
        }
        output.append(contentsOf: Unicode.Normalization.Form.kc.normalize(scalars[start...]))
        return output
    }

    func admit(_ scalars: some Swift.Sequence<Unicode.Scalar>, as strings: Strings) throws(IETF.RFC.`3454`.Error) {
        for scalar in scalars {
            if prohibits(scalar) { throw .prohibited(scalar) }
            if strings == .stored, unassigned.contains(scalar) { throw .unassigned(scalar) }
        }
    }

    func map(_ string: String, as strings: Strings) throws(IETF.RFC.`3454`.Error) -> [Unicode.Scalar] {
        var mapped: [Unicode.Scalar] = []
        mapped.reserveCapacity(string.unicodeScalars.count)
        for scalar in string.unicodeScalars {
            if strings == .stored, unassigned.contains(scalar) { throw .unassigned(scalar) }
            append(scalar, to: &mapped)
        }
        return mapped
    }

    func prohibits(_ scalar: Unicode.Scalar) -> Bool {
        prohibited.contains { $0.contains(scalar) }
    }

    func append(_ scalar: Unicode.Scalar, to mapped: inout some RangeReplaceableCollection<Unicode.Scalar>) {
        for mapping in mappings where mapping.table.contains(scalar) {
            if let replacement = mapping.replacement {
                mapped.append(contentsOf: replacement)
            } else if let scalars = mapping.table.scalars(for: scalar) {
                mapped.append(contentsOf: scalars.lazy.compactMap(Unicode.Scalar.init))
            } else {
                mapped.append(scalar)
            }
            return
        }
        mapped.append(scalar)
    }

    static func check(_ scalars: [Unicode.Scalar]) throws(IETF.RFC.`3454`.Error) {
        if let scalar = scalars.first(where: IETF.RFC.`3454`.Table.c8.contains) { throw .prohibited(scalar) }
        guard scalars.contains(where: IETF.RFC.`3454`.Table.d1.contains) else { return }
        guard !scalars.contains(where: IETF.RFC.`3454`.Table.d2.contains),
            let first = scalars.first, IETF.RFC.`3454`.Table.d1.contains(first),
            let last = scalars.last, IETF.RFC.`3454`.Table.d1.contains(last)
        else { throw .bidirectional }
    }
}
