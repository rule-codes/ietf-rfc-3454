internal import Unicode_Normalization

extension IETF.RFC.`3454`.Profile {

    @frozen public struct Mapping: Sendable, Hashable {

        public let table: IETF.RFC.`3454`.Table

        public let replacement: [Unicode.Scalar]?

        public init(_ table: IETF.RFC.`3454`.Table, to replacement: [Unicode.Scalar]? = nil) {
            self.table = table
            self.replacement = replacement
        }
    }
}
