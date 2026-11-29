# 29 · `core:net`：地址、UDP 与 TCP

## 你将学会

- `Address` / `Endpoint` / `Host` 的表示与文本转换
- IPv4/IPv6 解析、`split_port` / `join_port`、错误路径
- UDP 无连接回环：bind、send、recv
- TCP 监听/接受/连接与字节流语义
- `thread.create_and_start_with_data` 驱动回环服务器
- socket 的所有权与关闭

## 对应资料

- `odin doc core:net`
- [Odin Overview — Foreign system](https://odin-lang.org/docs/overview/#foreign-system)
- `$ODIN_ROOT/core/net/doc.odin`
- [Beej's Guide to Network Programming](https://beej.us/guide/bgnet/)

## 应用背景

`core:net` 是跨平台 Berkeley sockets 的 Odin 封装：DNS 解析、TCP、UDP、
网络接口枚举、Unix socket 等。它的 API 保持显式：

```odin
listener, err := net.listen_tcp({net.IP4_Loopback, 0})
client, err := net.dial_tcp_from_endpoint(local)
n, err := net.send_tcp(client, payload)
```

错误用 union 返回值表示，不用异常；每个 socket 都要 `close`。端口 `0` 表示
“让内核分配临时端口”，随后用 `bound_endpoint` 查询实际端口——这是测试和
本地服务常用的模式。

TCP 是字节流：一次 `send` 可能对应多次 `recv`，应用层需要长度前缀或分隔符。
UDP 保留消息边界，但可能丢包/乱序。选择协议前先明确可靠性需求。

## 怎么练

```sh
./koans 29
```

## 提示

- `IP4_Address` 是 `[4]u8` 的 distinct 类型；`IP6_Address` 是 `[8]u16be`。
- IPv6 端点文本必须写成 `[::1]:9000`，否则冒号会与端口分隔符冲突。
- `split_port` 在“没有端口”时返回 `ok=true, port=0`；只有端口不是数字或
  越界才返回 `false`。
- `parse_endpoint` 返回 `ok=false` 表示输入不合法，不是运行时错误。
- `make_bound_udp_socket(addr, 0)` 绑定后记得 `net.close`。
- UDP 的 `recv_udp` 还返回发送方端点，可用于回复。
- TCP 服务端必须先 `listen_tcp`，再在循环中 `accept_tcp`。
- `dial_tcp_from_endpoint` 连接的是监听端点的地址与端口。
- 线程函数签名是 `proc(^thread.Thread)` 或配合 `create_and_start_with_data`
  的 `proc(rawptr)`；`thread.join` 后还要 `thread.destroy`。
- 回环测试不要依赖外部网络，也不要使用固定端口，避免并行测试冲突。
- 真实服务需要处理部分读写、超时、取消和优雅关闭；本章只覆盖最小闭环。

## 延伸

- 给回显服务器加长度前缀，支持多条消息与大于缓冲区的消息。
- 用 `net.recv_any` / `send_any` 写同时支持 TCP/UDP 的抽象。
- 用 `net.get_network_interfaces` 列出本机地址。
- 用 `core:net` 的 DNS API 解析域名，并与 `dial_tcp_from_hostname_and_port_string`
  对比。
