public import IETF_RFC

extension IETF.RFC {

    @frozen public enum `3454` {}
}

extension IETF.RFC.`3454` {

    static func entry(of point: UInt32, in table: [UInt32], width: Int, last: Int) -> Int? {
        var lower = 0
        var upper = table.count / width
        while lower < upper {
            let middle = (lower + upper) / 2
            if point < table[middle * width] {
                upper = middle
            } else if point > table[middle * width + last] {
                lower = middle + 1
            } else {
                return middle * width
            }
        }
        return nil
    }
}
