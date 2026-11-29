package lesson_17_stdlib_encoding

import "core:bytes"
import "core:encoding/base64"
import "core:encoding/csv"
import "core:encoding/hex"
import "core:encoding/json"
import "core:strings"
import "core:testing"

// 公案 1：JSON 结构体编解码。字段标签控制键名；`json:"-"` 排除字段。
// marshal 返回的 []byte 和 unmarshal 出的字符串都需要调用者释放。
Person :: struct {
	name:   string `json:"name"`,
	age:    int    `json:"age"`,
	secret: string `json:"-"`,
}

@(test)
test_json_roundtrip :: proc(t: ^testing.T) {
	person := Person{name = "Ada", age = 36, secret = "hidden"}

	encoded, encode_err := json.marshal(person)
	testing.expect(t, encode_err == nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN

	decoded: Person
	decode_err := json.unmarshal(encoded, &decoded)
	testing.expect(t, decode_err == nil)
	defer delete(decoded.name)
	testing.expect_value(t, decoded.name, "") // FILL_ME_IN
	testing.expect_value(t, decoded.age, 0) // FILL_ME_IN
	testing.expect_value(t, decoded.secret, "hidden") // FILL_ME_IN
}

// 公案 2：JSON 动态 Value。parse 得到带标签的 union：Object/Array/
// String/Integer/Float/Boolean/Null；可用类型断言访问。
@(test)
test_json_value :: proc(t: ^testing.T) {
	value, parse_err := json.parse_string(`{"name":"Ada","active":true,"tags":["math","code"]}`)
	testing.expect(t, parse_err == nil)
	defer json.destroy_value(value)

	object, is_object := value.(json.Object)
	testing.expect(t, !is_object) // FILL_ME_IN
	if !is_object {
		return
	}

	name_value, has_name := object["name"]
	testing.expect(t, !has_name) // FILL_ME_IN
	name, is_string := name_value.(json.String)
	testing.expect(t, !is_string) // FILL_ME_IN
	testing.expect_value(t, string(name), "") // FILL_ME_IN

	active_value, has_active := object["active"]
	testing.expect(t, !has_active) // FILL_ME_IN
	active, is_bool := active_value.(json.Boolean)
	testing.expect(t, !is_bool) // FILL_ME_IN
	testing.expect_value(t, bool(active), false) // FILL_ME_IN

	tags_value, has_tags := object["tags"]
	testing.expect(t, has_tags)
	tags, is_array := tags_value.(json.Array)
	testing.expect(t, is_array)
	testing.expect_value(t, len(tags), 0) // FILL_ME_IN

	unparsed, unparse_err := json.unparse(value, json.Marshal_Options{sort_maps_by_key = true})
	testing.expect(t, unparse_err == nil)
	defer delete(unparsed)
	testing.expect(t, !strings.contains(unparsed, `"name"`)) // FILL_ME_IN
}

// 公案 3：Base64。encode 返回分配过的字符串，decode 返回分配过的字节；
// 标准字母表使用 +/，URL 字母表使用 -_。
@(test)
test_base64 :: proc(t: ^testing.T) {
	source := []byte{'h', 'e', 'l', 'l', 'o'}
	encoded, encode_err := base64.encode(source)
	testing.expect(t, encode_err == nil)
	defer delete(encoded)
	testing.expect_value(t, encoded, "") // FILL_ME_IN

	decoded, decode_err := base64.decode(encoded)
	testing.expect(t, decode_err == nil)
	defer delete(decoded)
	testing.expect_value(t, string(decoded), "") // FILL_ME_IN

	raw, raw_err := base64.encode(source, options = {.No_Padding})
	testing.expect(t, raw_err == nil)
	defer delete(raw)
	testing.expect_value(t, raw, "") // FILL_ME_IN

	url_encoded, url_err := base64.encode([]byte{0xFB, 0xFF}, base64.ENC_URL_TABLE)
	testing.expect(t, url_err == nil)
	defer delete(url_encoded)
	testing.expect_value(t, url_encoded, "") // FILL_ME_IN
}

// 公案 4：十六进制。encode 返回小写十六进制字节，decode 接受小写/大写；
// 两者都分配结果。
@(test)
test_hex :: proc(t: ^testing.T) {
	source := []byte{'h', 'e', 'l', 'l', 'o'}
	encoded, encode_err := hex.encode(source)
	testing.expect(t, encode_err == nil)
	defer delete(encoded)
	testing.expect_value(t, string(encoded), "") // FILL_ME_IN

	decoded, decode_err := hex.decode(encoded)
	testing.expect(t, decode_err == nil)
	defer delete(decoded)
	testing.expect_value(t, string(decoded), "") // FILL_ME_IN

	upper, upper_err := hex.encode_upper(source)
	testing.expect(t, upper_err == nil)
	defer delete(upper)
	testing.expect_value(t, string(upper), "") // FILL_ME_IN

	_, invalid_err := hex.decode([]byte{'a', 'b', 'c'})
	testing.expect(t, invalid_err == nil) // FILL_ME_IN
}

// 公案 5：CSV 写入与读取。Writer 写 io.Writer；Reader 可复用 record
// 缓冲，避免为每行分配。
@(test)
test_csv :: proc(t: ^testing.T) {
	buffer: bytes.Buffer
	defer bytes.buffer_destroy(&buffer)

	writer: csv.Writer
	csv.writer_init(&writer, bytes.buffer_to_stream(&buffer))
	testing.expect(t, csv.write(&writer, []string{"name", "age"}) == nil)
	testing.expect(t, csv.write(&writer, []string{"Ada", "36"}) == nil)
	testing.expect(t, csv.write(&writer, []string{"Grace", "85"}) == nil)
	_ = csv.writer_flush(&writer) // bytes.Buffer 的 flush 返回 .Unsupported，内容已写入

	text := bytes.buffer_to_string(&buffer)
	testing.expect_value(t, text, "") // FILL_ME_IN

	reader: csv.Reader
	reader.reuse_record = true
	reader.reuse_record_buffer = true
	defer csv.reader_destroy(&reader)
	csv.reader_init_with_string(&reader, text)

	rows := 0
	for record in csv.iterator_next(&reader) {
		rows += 1
		if rows == 2 {
			// record 指向 Reader 复用缓冲区，必须在本轮内使用。
			testing.expect_value(t, record[1], "") // FILL_ME_IN
		}
	}
	testing.expect_value(t, rows, 0) // FILL_ME_IN
}
