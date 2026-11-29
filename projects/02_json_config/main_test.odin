package main

import "core:strings"
import "core:testing"

as_bytes :: proc(s: string) -> []u8 {
	return transmute([]u8)s
}

@(test)
test_defaults_for_empty_object :: proc(t: ^testing.T) {
	config, err := load_config(as_bytes(`{}`))
	testing.expect_value(t, err, Config_Error.None)
	defer destroy_config(&config)

	testing.expect_value(t, config.host, "localhost")
	testing.expect_value(t, config.port, 8080)
	testing.expect_value(t, config.debug, false)
}

@(test)
test_parse_explicit_fields :: proc(t: ^testing.T) {
	data := `{"host": "example.com", "port": 443, "debug": true}`
	config, err := load_config(transmute([]u8)data)
	testing.expect_value(t, err, Config_Error.None)
	defer destroy_config(&config)

	testing.expect_value(t, config.host, "example.com")
	testing.expect_value(t, config.port, 443)
	testing.expect_value(t, config.debug, true)
}

@(test)
test_reject_bad_json :: proc(t: ^testing.T) {
	config, err := load_config(as_bytes(`{"host": }`))
	testing.expect_value(t, err, Config_Error.Bad_JSON)
	testing.expect_value(t, config.host, "")
	testing.expect_value(t, config.port, 0)
}

@(test)
test_reject_invalid_port :: proc(t: ^testing.T) {
	config, err := load_config(as_bytes(`{"port": 70000}`))
	testing.expect_value(t, err, Config_Error.Invalid_Port)
	testing.expect_value(t, config.host, "")
	testing.expect_value(t, config.port, 0)
}

@(test)
test_save_roundtrip :: proc(t: ^testing.T) {
	original, err := load_config(as_bytes(`{"host": "odin-lang.org", "port": 80}`))
	testing.expect_value(t, err, Config_Error.None)
	defer destroy_config(&original)

	encoded, save_err := save_config(original)
	testing.expect_value(t, save_err, Config_Error.None)
	defer delete(encoded)
	testing.expect(t, strings.contains(string(encoded), `"host": "odin-lang.org"`))
	testing.expect(t, strings.contains(string(encoded), `"port": 80`))

	decoded, decode_err := load_config(encoded)
	testing.expect_value(t, decode_err, Config_Error.None)
	defer destroy_config(&decoded)
	testing.expect_value(t, decoded.host, "odin-lang.org")
	testing.expect_value(t, decoded.port, 80)
}
