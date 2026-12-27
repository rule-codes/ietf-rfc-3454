public import IETF_RFC

extension IETF.RFC {

    public enum `3454` {}
}

extension IETF.RFC.`3454` {

    static func entry<Entry>(
        of point: UInt32,
        in table: [Entry],
        first: (Entry) -> UInt32,
        last: (Entry) -> UInt32
    ) -> Entry? {
        var lower = 0
        var upper = table.count
        while lower < upper {
            let middle = (lower &+ upper) &>> 1
            let entry = table[middle]
            if point < first(entry) {
                upper = middle
            } else if point > last(entry) {
                lower = middle &+ 1
            } else {
                return entry
            }
        }
        return nil
    }
}
