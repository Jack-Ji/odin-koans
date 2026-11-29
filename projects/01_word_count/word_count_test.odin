package main

import "core:slice"
import "core:testing"

@(test)
test_count_words :: proc(t: ^testing.T) {
	counts := count_words("the cat and the dog. The cat!")
	defer destroy_counts(counts)

	testing.expect_value(t, len(counts), 4)
	testing.expect_value(t, counts["the"], 3)
	testing.expect_value(t, counts["cat"], 2)
	testing.expect_value(t, counts["and"], 1)
}

@(test)
test_count_words_empty_and_punctuation :: proc(t: ^testing.T) {
	counts := count_words("  ... ,,, !!!  odin, odin. ODIN?  ")
	defer destroy_counts(counts)

	testing.expect_value(t, len(counts), 1)
	testing.expect_value(t, counts["odin"], 3)
}

@(test)
test_sorted_counts :: proc(t: ^testing.T) {
	counts := count_words("b a b c b a d")
	defer destroy_counts(counts)
	entries := sorted_counts(counts)
	defer delete(entries)

	testing.expect_value(t, len(entries), 4)
	testing.expect_value(t, entries[0].word, "b")
	testing.expect_value(t, entries[0].count, 3)
	testing.expect_value(t, entries[1].word, "a")
	testing.expect_value(t, entries[1].count, 2)
}

@(test)
test_sorted_ties_are_alphabetical :: proc(t: ^testing.T) {
	counts := count_words("z y x")
	defer destroy_counts(counts)
	entries := sorted_counts(counts)
	defer delete(entries)

	words := slice.mapper(entries, proc(entry: Word_Count) -> string {
		return entry.word
	}) or_else nil
	defer delete(words)
	testing.expect_value(t, len(words), 3)
	testing.expect_value(t, words[0], "x")
	testing.expect_value(t, words[1], "y")
	testing.expect_value(t, words[2], "z")
}
