package lesson_17_stdlib_encoding

import "core:encoding/base64"
import "core:encoding/json"
import "core:testing"

Review_Person :: struct {
	name: string `json:"name"`,
	age:  int    `json:"age"`,
}

// 混合复习：JSON 往返与 base64。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	person := Review_Person{name = "Ada", age = 36}
	encoded, err := json.marshal(person)
	testing.expect(t, err == nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN

	decoded: Review_Person
	decode_err := json.unmarshal(encoded, &decoded)
	testing.expect(t, decode_err == nil)
	defer delete(decoded.name)
	testing.expect_value(t, decoded.name, "") // FILL_ME_IN
	testing.expect_value(t, decoded.age, 0) // FILL_ME_IN

	b64, b64_err := base64.encode(transmute([]byte)string("hello"))
	testing.expect(t, b64_err == nil)
	defer delete(b64)
	testing.expect_value(t, b64, "") // FILL_ME_IN
}
