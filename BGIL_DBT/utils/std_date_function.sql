-- STD_DATE: converts a date written in any common layout to DD/MM/YYYY text.
-- A value it cannot convert is returned exactly as it came in. NULL stays NULL.
--
--   SELECT BAGIC_PREPROD_CURATED_DB.UTILS.STD_DATE(DATEOFBIRTH) FROM SAT_PARTY_IDENTITY;
--
-- Optional arguments:
--   DAY_FIRST  TRUE (default): 05/07/1954 is 5 July. FALSE: 7 May.
--              A value that only works one way round (12/31/2020) is always read that way.
--   YY_START   first year of the 100-year window for two-digit years. Default: the 100 years
--              ending this year (80 -> 1980, 15 -> 2015). Use 1950 for future dates (30 -> 2030).
--
-- Converted:
--   17/12/1980  17-12-1980  17.12.1980  17 12 1980  17/12/80  12/31/1980
--   1980-12-17  1980/12/17  1980-12-17 10:20:30.000  1980-12-17T10:20:30
--   17-DEC-1980  17-Dec-80  17 December 1980  17th Dec 1980  Dec 17, 1980  1980-DEC-17
--   19801217  17121980  1121980  171280  801217  19801217102030
--   29572  29572.75  (Excel day numbers)
-- Returned unchanged:
--   years that are not 2 or 4 digits, or are below 1000 (01/01/984, 06/09/0076),
--   dates that do not exist (31/02/1990), and values without a day, month and year (NA, 1985, 12/1980).

CREATE OR REPLACE FUNCTION BAGIC_PREPROD_CURATED_DB.UTILS.STD_DATE(VAL VARCHAR, DAY_FIRST BOOLEAN DEFAULT TRUE, YY_START FLOAT DEFAULT NULL)
RETURNS VARCHAR
LANGUAGE JAVASCRIPT
COMMENT = 'Any date text to DD/MM/YYYY. Values it cannot convert are returned unchanged.'
AS
$$
if (VAL === undefined || VAL === null) { return null; }

var MONTHS = {JAN: 1, FEB: 2, MAR: 3, APR: 4, MAY: 5, JUN: 6, JUL: 7, AUG: 8, SEP: 9, OCT: 10, NOV: 11, DEC: 12};
var dayFirst = (DAY_FIRST === undefined || DAY_FIRST === null) ? true : DAY_FIRST;
var yyStart = (YY_START === undefined || YY_START === null || YY_START <= 0)
    ? new Date().getFullYear() - 99 : Math.floor(YY_START);

function pad(n, w) { var s = String(n); while (s.length < w) { s = '0' + s; } return s; }

function lastDay(y, m) {
    if (m === 2) { return (y % 4 === 0 && (y % 100 !== 0 || y % 400 === 0)) ? 29 : 28; }
    return (m === 4 || m === 6 || m === 9 || m === 11) ? 30 : 31;
}

// DD/MM/YYYY for a real calendar date with a year from 1000 to 9999, otherwise null
function out(d, m, y) {
    if (!(y >= 1000 && y <= 9999 && m >= 1 && m <= 12 && d >= 1 && d <= lastDay(y, m))) { return null; }
    return pad(d, 2) + '/' + pad(m, 2) + '/' + pad(y, 4);
}

// Year as written: 2 digits go into the 100-year window, 4 digits are used as they are.
// Any other length gives NaN, so the value is returned unchanged.
function year(t) {
    var y = parseInt(t, 10);
    if (t.length === 4) { return y; }
    if (t.length !== 2) { return NaN; }
    var c = yyStart - (yyStart % 100) + y;
    return c < yyStart ? c + 100 : c;
}

// Day and month in the preferred order, or the other way round if only that is a real date
function dm(a, b, y) {
    var p = parseInt(a, 10), q = parseInt(b, 10);
    var first = dayFirst ? out(p, q, y) : out(q, p, y);
    if (first !== null) { return first; }
    return dayFirst ? out(q, p, y) : out(p, q, y);
}

// Digits only: YYYYMMDD[HHMI[SS]], DDMMYYYY, DMMYYYY, DDMMYY, YYMMDD
function digits(n) {
    if (n.length === 12 || n.length === 14) { n = n.substr(0, 8); }
    if (n.length === 7) { n = '0' + n; }
    if (n.length === 8) {
        if (/^(19|20)/.test(n)) {
            var ymd = out(parseInt(n.substr(6, 2), 10), parseInt(n.substr(4, 2), 10), parseInt(n.substr(0, 4), 10));
            if (ymd !== null) { return ymd; }
        }
        return dm(n.substr(0, 2), n.substr(2, 2), year(n.substr(4, 4)));
    }
    if (n.length === 6) {
        var dmy = dm(n.substr(0, 2), n.substr(2, 2), year(n.substr(4, 2)));
        if (dmy !== null) { return dmy; }
        return out(parseInt(n.substr(4, 2), 10), parseInt(n.substr(2, 2), 10), year(n.substr(0, 2)));
    }
    return null;
}

function parse(s) {
    if (s === '') { return null; }

    // Excel day number: 29572 or 29572.75 (days since 30/12/1899)
    if (/^\d{5}([.,]\d+)?$/.test(s)) {
        var x = new Date(Date.UTC(1899, 11, 30) + parseInt(s, 10) * 86400000);
        return out(x.getUTCDate(), x.getUTCMonth() + 1, x.getUTCFullYear());
    }

    // Drop the T of ISO timestamps, any time of day, and ordinal suffixes (17TH -> 17)
    var t = s.replace(/(\d)T(?=\d{1,2}:)/g, '$1 ')
             .replace(/\d{1,2}:\d{2}(:\d{2}([.,]\d+)?)?( ?[AP]\.?M\.?)?/g, ' ')
             .replace(/(\d)(ST|ND|RD|TH)/g, '$1');
    var nums = t.match(/\d+/g) || [];
    var mon = t.match(/(?:^|[^A-Z])(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)/);

    if (mon) {
        // Month name: 17-DEC-1980, Dec 17 1980, 17-DEC-80, 1980-DEC-17
        if (nums.length < 2) { return null; }
        if (nums[0].length > 2) { return out(parseInt(nums[1], 10), MONTHS[mon[1]], year(nums[0])); }
        return out(parseInt(nums[0], 10), MONTHS[mon[1]], year(nums[1]));
    }
    if (nums.length >= 3) {
        if (nums[0].length > 2) {
            // Year first: 1980-12-17, 1980/12/17, and 1980-17-12 when only that is a real date
            var yf = year(nums[0]);
            var iso = out(parseInt(nums[2], 10), parseInt(nums[1], 10), yf);
            return iso !== null ? iso : out(parseInt(nums[1], 10), parseInt(nums[2], 10), yf);
        }
        // Day (or month) first with any separator: 17/12/1980, 17-12-80, 12/31/1980
        return dm(nums[0], nums[1], year(nums[2]));
    }
    if (nums.length === 1) { return digits(nums[0]); }
    return null;
}

var result = parse(String(VAL).replace(/[\s\u00A0]+/g, ' ').trim().toUpperCase());
return result === null ? VAL : result;
$$;


-- Check after creating: every row should show OK = TRUE.
SELECT RAW, EXPECTED, BAGIC_PREPROD_CURATED_DB.UTILS.STD_DATE(RAW) AS ACTUAL, EQUAL_NULL(ACTUAL, EXPECTED) AS OK
FROM VALUES
    ('27/8/2007',               '27/08/2007'),
    ('05-07-1954',              '05/07/1954'),
    ('02101985',                '02/10/1985'),
    ('17/12/80',                '17/12/1980'),
    ('12/31/2020',              '31/12/2020'),
    ('1967-01-11 00:00:00.000', '11/01/1967'),
    ('2013-04-28T20:57:01',     '28/04/2013'),
    ('17-DEC-1980',             '17/12/1980'),
    ('Dec 17, 1980',            '17/12/1980'),
    ('19801217',                '17/12/1980'),
    ('29572',                   '17/12/1980'),
    ('01/01/984',               '01/01/984'),
    ('06/09/0076',              '06/09/0076'),
    ('31/02/1990',              '31/02/1990'),
    ('NA',                      'NA')
AS T(RAW, EXPECTED);
