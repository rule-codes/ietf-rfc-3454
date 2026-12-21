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
}

extension `IETF.RFC.3454 Tests`.Test.`Edge Case` {

    typealias Test = `IETF.RFC.3454 Tests`.Test

    @Test
    func `a profile refuses prohibited, unassigned and mixed-direction strings`() {
        #expect(throws: IETF.RFC.`3454`.Error.prohibited("\u{0007}")) { try Test.profile.prepare("\u{0007}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.unassigned("\u{0221}")) { try Test.profile.prepare("\u{0221}", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("\u{05D0}a", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.bidirectional) { try Test.profile.prepare("\u{05D0}1", as: .stored) }
        #expect(throws: IETF.RFC.`3454`.Error.prohibited("\u{200E}")) { try Test.profile.prepare("a\u{200E}", as: .stored) }
    }

    @Test
    func `a query allows unassigned code points`() throws {
        #expect(try Test.profile.prepare("\u{0221}", as: .query) == "\u{0221}")
    }
}
