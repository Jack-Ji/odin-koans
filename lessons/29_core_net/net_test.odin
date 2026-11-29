package lesson_29_core_net

import "core:net"
import "core:strings"
import "core:testing"
import "core:thread"

// 公案 1：地址与端点。Address 是 IP4/IP6 的 union；Endpoint 是地址 + 端口。
// 文本解析与格式化必须处理 IPv6 的方括号。
@(test)
test_addresses_and_endpoints :: proc(t: ^testing.T) {
	ip, ok := net.parse_ip4_address("127.0.0.1:8080")
	testing.expect_value(t, ok, false) // FILL_ME_IN
	testing.expect_value(t, ip[0], 0) // FILL_ME_IN
	testing.expect_value(t, ip[3], 0) // FILL_ME_IN

	ep, ep_ok := net.parse_endpoint("127.0.0.1:8080")
	testing.expect_value(t, ep_ok, false) // FILL_ME_IN
	testing.expect_value(t, ep.port, 0) // FILL_ME_IN
	v4, is_v4 := ep.address.(net.IP4_Address)
	testing.expect_value(t, is_v4, false) // FILL_ME_IN
	testing.expect_value(t, v4[2], 0) // FILL_ME_IN
	testing.expect_value(t, net.endpoint_to_string(ep), "") // FILL_ME_IN

	host, port, split_ok := net.split_port("example.com:443")
	testing.expect_value(t, split_ok, false) // FILL_ME_IN
	testing.expect_value(t, host, "") // FILL_ME_IN
	testing.expect_value(t, port, 0) // FILL_ME_IN
	b: strings.Builder
	defer strings.builder_destroy(&b)
	testing.expect_value(t, net.join_port(host, port, &b), "") // FILL_ME_IN

	v6, v6_ok := net.parse_endpoint("[::1]:9000")
	testing.expect_value(t, v6_ok, false) // FILL_ME_IN
	testing.expect_value(t, net.endpoint_to_string(v6), "") // FILL_ME_IN
}

// 公案 2：解析失败不是异常。端口越界、IPv4 段越界都返回 ok=false，
// 调用者决定如何提示。
@(test)
test_endpoint_errors :: proc(t: ^testing.T) {
	_, bad_port := net.parse_endpoint("127.0.0.1:99999")
	testing.expect_value(t, bad_port, false) // FILL_ME_IN
	_, bad_ip := net.parse_ip4_address("999.0.0.1")
	testing.expect_value(t, bad_ip, false) // FILL_ME_IN
	host, port, split_ok := net.split_port("example.com:abc")
	testing.expect_value(t, split_ok, false) // FILL_ME_IN
	testing.expect_value(t, host, "") // FILL_ME_IN
	testing.expect_value(t, port, 0) // FILL_ME_IN
}

// 公案 3：UDP 回环。绑定端口 0 让内核选择临时端口；bound_endpoint
// 返回实际地址。UDP 保留消息边界，不需要连接。
@(test)
test_udp_loopback :: proc(t: ^testing.T) {
	sock, err := net.make_bound_udp_socket(net.IP4_Loopback, 0)
	testing.expect_value(t, err, nil)
	defer net.close(sock)

	local, bound_err := net.bound_endpoint(sock)
	testing.expect_value(t, bound_err, nil)
	testing.expect_value(t, local.port != 0, false) // FILL_ME_IN
	testing.expect_value(t, local.address == net.Address(net.IP4_Loopback), false) // FILL_ME_IN

	payload := transmute([]byte)string("ping")
	sent, send_err := net.send_udp(sock, payload, local)
	testing.expect_value(t, send_err, nil)
	testing.expect_value(t, sent, 0) // FILL_ME_IN

	buf: [16]u8
	received, remote, recv_err := net.recv_udp(sock, buf[:])
	testing.expect_value(t, recv_err, nil)
	testing.expect_value(t, received, 0) // FILL_ME_IN
	testing.expect_value(t, string(buf[:received]), "") // FILL_ME_IN
	testing.expect_value(t, remote.port == local.port, false) // FILL_ME_IN
}

// 公案 4：TCP 回环回显。TCP 是字节流，需要先 listen/accept 建立连接。
// 服务端在独立线程中接受连接，客户端发送后读取回显。
Server :: struct {
	listener: net.TCP_Socket,
	buf:      [16]u8,
	n:        int,
	accepted: bool,
}

server_echo :: proc(data: rawptr) {
	s := cast(^Server)data
	client, _, err := net.accept_tcp(s.listener)
	if err != nil {
		return
	}
	s.accepted = true
	n, _ := net.recv_tcp(client, s.buf[:])
	s.n = n
	if n > 0 {
		net.send_tcp(client, s.buf[:n])
	}
	net.close(client)
}

@(test)
test_tcp_echo :: proc(t: ^testing.T) {
	listener, listen_err := net.listen_tcp({net.IP4_Loopback, 0})
	testing.expect_value(t, listen_err, nil)
	defer net.close(listener)

	local, bound_err := net.bound_endpoint(listener)
	testing.expect_value(t, bound_err, nil)
	testing.expect_value(t, local.port != 0, false) // FILL_ME_IN

	server: Server
	server.listener = listener
	th := thread.create_and_start_with_data(&server, server_echo)
	defer {
		thread.join(th)
		thread.destroy(th)
	}

	client, dial_err := net.dial_tcp_from_endpoint(local)
	testing.expect_value(t, dial_err, nil)
	defer net.close(client)

	payload := transmute([]byte)string("hello")
	sent, send_err := net.send_tcp(client, payload)
	testing.expect_value(t, send_err, nil)
	testing.expect_value(t, sent, 0) // FILL_ME_IN

	echo: [16]u8
	received, recv_err := net.recv_tcp(client, echo[:])
	testing.expect_value(t, recv_err, nil)
	testing.expect_value(t, received, 0) // FILL_ME_IN
	testing.expect_value(t, string(echo[:received]), "") // FILL_ME_IN

	peer, peer_err := net.peer_endpoint(client)
	testing.expect_value(t, peer_err, nil)
	testing.expect_value(t, peer.port == local.port, false) // FILL_ME_IN

	thread.join(th)
	testing.expect_value(t, server.accepted, false) // FILL_ME_IN
	testing.expect_value(t, server.n, 0) // FILL_ME_IN
	testing.expect_value(t, string(server.buf[:server.n]), "") // FILL_ME_IN
}
