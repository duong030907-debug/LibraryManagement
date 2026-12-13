package com.tdc.nhom6.doanjava1.service;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

public final class ReviewFilter {
    private ReviewFilter() {}

    // Match whole words/phrases, not substrings of innocent words.
    // Keep accents for profanity to avoid conflating ordinary Vietnamese words.
    private static final Pattern PROFANITY = Pattern.compile(
        "(?<![\\p{L}\\p{N}\\p{M}])(?:địt|đụ|đéo|đếch|lồn|cặc|buồi|đĩ|chó chết|"
        + "địt mẹ|đụ má|đụ mẹ|đù má|đmm|đm|dmm|dm|vcl|vl|"
        + "dit me|du ma|deo|lon me|cac lon|fuck(?:ing)?|shit|bullshit|bitch|asshole|motherfucker)"
        + "(?![\\p{L}\\p{N}\\p{M}])");

    public static boolean containsProfanity(String comment) {
        String normalized = Normalizer.normalize(comment == null ? "" : comment, Normalizer.Form.NFC)
            .toLowerCase(Locale.ROOT).replaceAll("\\s+", " ");
        return PROFANITY.matcher(normalized).find();
    }

    public static String searchKey(String value) {
        return Normalizer.normalize(value == null ? "" : value, Normalizer.Form.NFD)
            .replaceAll("\\p{M}+", "").toLowerCase(Locale.ROOT).replace('đ', 'd').strip();
    }
}
