package lesson_29_core_net

import "core:net"
import "core:testing"

// 混合复习：IPv4 地址、端点解析与格式化。
@(test)
test_mixed_review :: proc(t: ^testing.T) {
	ip, ok := net.parse_ip4_address("127.0.0.1:8080")
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, ip[0], 0) // FILL_ME_IN
	testing.expect_value(t, ip[3], 0) // FILL_ME_IN

	ep, ep_ok := net.parse_endpoint("127.0.0.1:8080")
	testing.expect_value(t, ep_ok, false) // FILL_ME_IN
	testing.expect_value(t, ep.port, 0) // FILL_ME_IN
	testing.expect_value(t, net.endpoint_to_string(ep), "") // FILL_ME_IN
}
