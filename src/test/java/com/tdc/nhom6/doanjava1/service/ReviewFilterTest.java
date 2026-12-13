package com.tdc.nhom6.doanjava1.service;

import org.junit.Test;
import static org.junit.Assert.*;

public class ReviewFilterTest {
    @Test public void findsVietnameseAndEnglishProfanity() {
        assertTrue(ReviewFilter.containsProfanity("Sách như ĐỊT!"));
        assertTrue(ReviewFilter.containsProfanity("đụ má"));
        assertTrue(ReviewFilter.containsProfanity("dm, sách dở"));
        assertTrue(ReviewFilter.containsProfanity("This is bullshit."));
        assertTrue(ReviewFilter.containsProfanity("lo\u0302\u0300n"));
    }

    @Test public void avoidsPartialWordsAndOrdinaryVietnamese() {
        assertFalse(ReviewFilter.containsProfanity("Các bạn đọc cuốn sách này."));
        assertFalse(ReviewFilter.containsProfanity("Sách lớn, đụng tới vấn đề đĩa."));
        assertFalse(ReviewFilter.containsProfanity("Scunthorpe, class, assignment"));
        assertFalse(ReviewFilter.containsProfanity(null));
    }

    @Test public void normalizesSearch() {
        assertEquals("doc sach", ReviewFilter.searchKey(" ĐỌC SÁCH "));
        assertEquals("", ReviewFilter.searchKey(null));
    }
}
