package main

import "core:encoding/json"
import "core:fmt"
import "core:os"
import "core:strings"

Config_Error :: enum {
	None,
	Bad_JSON,
	Invalid_Port,
}

Config :: struct {
	host:  string `json:"host"`,
	port:  int    `json:"port"`,
	debug: bool   `json:"debug"`,
}

load_config :: proc(data: []byte) -> (config: Config, err: Config_Error) {
	json_err := json.unmarshal(data, &config)
	if json_err != nil {
		delete(config.host)
		return Config{}, .Bad_JSON
	}

	if config.host == "" {
		config.host = "" // FILL_ME_IN: 默认 host
	}
	if config.port == 0 {
		config.port = 0 // FILL_ME_IN: 默认 port
	}
	if !validate_config(config) {
		delete(config.host)
		return Config{}, .Invalid_Port
	}
	return config, .None
}

validate_config :: proc(config: Config) -> bool {
	// FILL_ME_IN: host 非空且 port 在 1..65535。
	return false
}

save_config :: proc(config: Config) -> (data: []byte, err: Config_Error) {
	encoded, json_err := json.marshal(
		config,
		json.Marshal_Options{pretty = true, sort_maps_by_key = true},
	)
	if json_err != nil {
		return nil, .Bad_JSON
	}
	return encoded, .None
}

destroy_config :: proc(config: ^Config) {
	delete(config.host)
	config^ = {}
}

main :: proc() {
	if len(os.args) < 2 {
		fmt.eprintln("usage: json_config <config.json>")
		os.exit(1)
	}
	data, read_err := os.read_entire_file(os.args[1], context.allocator)
	if read_err != nil {
		fmt.eprintf("could not read %s: %v\n", os.args[1], read_err)
		os.exit(1)
	}
	defer delete(data)

	config, config_err := load_config(data)
	if config_err != .None {
		fmt.eprintf("invalid config (%s): %v\n", os.args[1], config_err)
		os.exit(1)
	}
	defer destroy_config(&config)

	fmt.printf("host  = %s\n", config.host)
	fmt.printf("port  = %d\n", config.port)
	fmt.printf("debug = %v\n", config.debug)

	encoded, encode_err := save_config(config)
	if encode_err != .None {
		fmt.eprintf("could not re-encode config: %v\n", encode_err)
		os.exit(1)
	}
	defer delete(encoded)
	fmt.println(string(encoded))
}
