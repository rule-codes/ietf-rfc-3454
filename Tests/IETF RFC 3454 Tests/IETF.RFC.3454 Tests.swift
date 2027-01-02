import IETF_RFC_3454
import Testing

enum `IETF.RFC.3454 Tests` {}

extension `IETF.RFC.3454 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.3454 Tests`.Test {

    static let profile = IETF.RFC.`3454`.Profile(
        mappings: [.init(.b1, to: []), .init(.b2)],
        normalized: true,
        prohibited: [.c21],
        bidirectional: true,
        unassigned: .a1
    )

    static func scalars(of string: String) -> [Unicode.Scalar] {
        Array(string.unicodeScalars)
    }

    static func plain(
        mappings: [IETF.RFC.`3454`.Profile.Mapping] = [],
        unassigned: IETF.RFC.`3454`.Table = .a1
    ) -> IETF.RFC.`3454`.Profile {
        .init(mappings: mappings, normalized: false, prohibited: [], bidirectional: false, unassigned: unassigned)
    }
}

extension `IETF.RFC.3454 Tests`.Test.Unit {

    typealias Test = `IETF.RFC.3454 Tests`.Test

    @Test
    func `the tables hold the code points the appendices list`() {
        #expect(IETF.RFC.`3454`.Table.a1.contains("\u{0221}"))
        #expect(IETF.RFC.`3454`.Table.b1.mapping(of: "\u{00AD}") == [])
        #expect(IETF.RFC.`3454`.Table.b2.mapping(of: "\u{00DF}") == ["s", "s"])
        #expect(IETF.RFC.`3454`.Table.b3.mapping(of: "A") == ["a"])
        #expect(IETF.RFC.`3454`.Table.c11.contains(" "))
        #expect(IETF.RFC.`3454`.Table.c12.contains("\u{00A0}"))
        #expect(IETF.RFC.`3454`.Table.c21.contains("\u{007F}"))
        #expect(IETF.RFC.`3454`.Table.c3.contains("\u{E000}"))
        #expect(IETF.RFC.`3454`.Table.c4.contains("\u{FFFF}"))
        #expect(IETF.RFC.`3454`.Table.c8.contains("\u{200E}"))
        #expect(IETF.RFC.`3454`.Table.c9.contains("\u{E0001}"))
        #expect(IETF.RFC.`3454`.Table.d1.contains("\u{05D0}"))
        #expect(IETF.RFC.`3454`.Table.d2.contains("A"))
    }

    @Test
    func `a profile maps, normalizes and keeps what it allows`() throws {
        #expect(try Test.profile.prepare("I\u{00AD}X", as: .stored) == "ix")
        #expect(try Test.profile.prepare("\u{2168}", as: .stored) == "ix")
        #expect(try Test.profile.prepare("\u{05D0}1\u{05D1}", as: .stored) == "\u{05D0}1\u{05D1}")
    }

    @Test(
        arguments: [
            (.a1, [0x0221, 0xEFFFD], [0x0220, 0xEFFFE]),
            (.b1, [0x00AD, 0xFEFF], [0x00AC, 0xFF00]),
            (.b2, [0x0041, 0x1D7BB], [0x0040, 0x1D7BC]),
            (.b3, [0x0041, 0x10425], [0x0040, 0x10426]),
            (.c11, [0x0020, 0x0020], [0x001F, 0x0021]),
            (.c12, [0x00A0, 0x3000], [0x009F, 0x3001]),
            (.c21, [0x0000, 0x007F], [0x0020, 0x0080]),
            (.c22, [0x0080, 0x1D17A], [0x007F, 0x1D17B]),
            (.c3, [0xE000, 0x10FFFD], [0xD7FF, 0x10FFFE]),
            (.c4, [0xFDD0, 0x10FFFF], [0xFDCF, 0x10FFFD]),
            (.c6, [0xFFF9, 0xFFFD], [0xFFF8, 0xFFFE]),
            (.c7, [0x2FF0, 0x2FFB], [0x2FEF, 0x2FFC]),
            (.c8, [0x0340, 0x206F], [0x033F, 0x2070]),
            (.c9, [0xE0001, 0xE007F], [0xE0000, 0xE0080]),
            (.d1, [0x05BE, 0xFEFC], [0x05BD, 0xFEFD]),
            (.d2, [0x0041, 0x10FFFD], [0x0040, 0x10FFFE]),
        ] as [(IETF.RFC.`3454`.Table, [UInt32], [UInt32])]
    )
    func `a table holds its first and last code point and none beside them`(
        table: IETF.RFC.`3454`.Table,
        inside: [UInt32],
        outside: [UInt32]
    ) {
        #expect(inside.compactMap(Unicode.Scalar.init).filter(table.contains).map(\.value) == inside)
        #expect(!outside.compactMap(Unicode.Scalar.init).contains(where: table.contains))
    }

    @Test(arguments: [(.b1, 27, 0), (.b2, 1371, 1561), (.b3, 838, 957)] as [(IETF.RFC.`3454`.Table, Int, Int)])
    func `a mapping table gives every code point its whole replacement`(table: IETF.RFC.`3454`.Table, points: Int, scalars: Int) {
        let mappings = (0...0x1FFFF as ClosedRange<UInt32>).lazy.compactMap(Unicode.Scalar.init).compactMap(table.mapping)
        var found = (points: 0, scalars: 0)
        for mapping in mappings {
            found.points += 1
            found.scalars += mapping.count
        }
        #expect(found == (points, scalars))
    }

    @Test
    func `the last entry of a mapping table and one of several scalars are read whole`() {
        #expect(IETF.RFC.`3454`.Table.b2.mapping(of: "\u{1D7BB}") == ["\u{03C3}"])
        #expect(IETF.RFC.`3454`.Table.b3.mapping(of: "\u{0390}") == ["\u{03B9}", "\u{0308}", "\u{0301}"])
        #expect(IETF.RFC.`3454`.Table.b3.mapping(of: "\u{10425}") == ["\u{1044D}"])
    }

    @Test
    func `an ASCII string is mapped as any other`() throws {
        #expect(try Test.profile.prepare("User", as: .stored) == "user")
        #expect(try Test.plain(mappings: [.init(.b2, to: ["\u{00E9}"])]).prepare("A1", as: .stored) == "\u{00E9}1")
    }

    @Test
    func `what an ASCII string is mapped to is normalized too`() throws {
        let profile = IETF.RFC.`3454`.Profile(
            mappings: [.init(.b2, to: ["\u{2168}"])],
            normalized: true,
            prohibited: [],
            bidirectional: false,
            unassigned: .a1
        )
        #expect(try profile.prepare("A1", as: .stored) == "IX1")
    }

    @Test
    func `a code point is mapped, not the bytes that encode it`() throws {
        let profile = Test.plain(mappings: [.init(.b1, to: []), .init(.b2, to: ["x"])])
        #expect(try profile.prepare("\u{00ED}", as: .stored) == "\u{00ED}")
    }

    @Test
    func `the first mapping that holds a code point replaces it`() throws {
        let profile = Test.plain(mappings: [.init(.c21), .init(.b2, to: ["x", "y"]), .init(.b2)])
        #expect(try profile.prepare("A\u{007F}1", as: .stored) == "xy\u{007F}1")
        #expect(try profile.prepare("\u{00C0}\u{007F}1", as: .stored) == "xy\u{007F}1")
    }

    @Test
    func `a profile that does not normalize or check direction keeps the string`() throws {
        #expect(try Test.plain().prepare("\u{2168}", as: .stored) == "\u{2168}")
        #expect(try Test.plain().prepare("\u{05D0}a", as: .stored) == "\u{05D0}a")
    }
}

extension `IETF.RFC.3454 Tests`.Test.`Edge Case` {

    typealias Test = `IETF.RFC.3454 Tests`.Test

    @Test
    func `a profile refuses prohibited, unassigned and mixed-direction strings`() {
        #expect(throws: IETF.RFC.`3454`.Error.prohibited("\u{0007}")) { try Test.profile.prepare("\u{0007}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.prohibited("\u{0007}")) { try Test.profile.prepare("\u{00E9}\u{0007}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.unassigned("\u{0221}")) { try Test.profile.prepare("\u{0221}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("\u{05D0}a", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("\u{05D0}1", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.prohibited("\u{200E}")) { try Test.profile.prepare("a\u{200E}", as: .stored) }
    }

    @Test
    func `a query allows unassigned code points`() throws {
        #expect(try Test.profile.prepare("\u{0221}", as: .query) == "\u{0221}")
    }

    @Test
    func `a query keeps a code point unassigned in Unicode 3.2 and normalizes around it`() throws {
        let prepared = try Test.profile.prepare("\u{2168}\u{1F100}\u{2168}", as: .query)
        #expect(Test.scalars(of: prepared) == ["i", "x", "\u{1F100}", "i", "x"])
        #expect(Test.scalars(of: try Test.profile.prepare("\u{1F100}", as: .query)) == ["\u{1F100}"])
    }

    @Test
    func `a combining mark unassigned in Unicode 3.2 is neither reordered nor composed across`() throws {
        let prepared = try Test.profile.prepare("a\u{0350}\u{0323}", as: .query)
        #expect(Test.scalars(of: prepared) == ["a", "\u{0350}", "\u{0323}"])
    }

    @Test
    func `a stored string holds no unassigned code point, before or after mapping`() throws {
        let profile = Test.plain(mappings: [.init(.b2, to: [" "])], unassigned: .c11)
        for string in ["a b", "\u{00E0} b"] {
            #expect(throws: IETF.RFC.`3454`.Error.unassigned(" ")) { try profile.prepare(string, as: .stored) }
            #expect(try profile.prepare(string, as: .query) == string)
        }
        #expect(throws: IETF.RFC.`3454`.Error.unassigned(" ")) { try profile.prepare("A", as: .stored) }
        #expect(try profile.prepare("A", as: .query) == " ")
    }

    @Test
    func `a right-to-left string begins and ends right to left`() throws {
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("1\u{05D0}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("\u{05D0}a\u{05D1}", as: .stored) }
        #expect(try Test.profile.prepare("\u{00E0}1", as: .stored) == "\u{00E0}1")
    }

    @Test
    func `no scalar is a surrogate, and only the B tables map`() {
        #expect(!IETF.RFC.`3454`.Table.c5.contains("\u{D7FF}"))
        #expect(!IETF.RFC.`3454`.Table.c5.contains("\u{E000}"))
        #expect(IETF.RFC.`3454`.Table.c11.mapping(of: " ") == nil)
        #expect(IETF.RFC.`3454`.Table.b2.mapping(of: "a") == nil)
    }
}
