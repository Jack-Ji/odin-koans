package lesson_22_data_oriented

import "base:intrinsics"
import "core:simd"
import "core:slice"
import "core:testing"

expect_slice :: proc(t: ^testing.T, got: []$T, want: []T, loc := #caller_location) {
	testing.expectf(t, slice.equal(got, want), "expected %v, got %v", want, got, loc = loc)
}

// 公案 1：bit_field 把多个小字段打包到整数后端中，适合标志位、协议头和
// 压缩存储。字段宽度在编译期指定；越界值会被截断。
Flags :: bit_field u16 {
	kind:     u8   | 3,
	priority: u8   | 4,
	enabled:  bool | 1,
}

@(test)
test_bit_fields :: proc(t: ^testing.T) {
	testing.expect_value(t, size_of(Flags), 0) // FILL_ME_IN

	f: Flags
	f.kind = 5
	f.priority = 10
	f.enabled = true
	testing.expect_value(t, f.kind, 0) // FILL_ME_IN
	testing.expect_value(t, f.priority, 0) // FILL_ME_IN
	testing.expect_value(t, f.enabled, false) // FILL_ME_IN

	// 3 位的 kind 只能保存 0..7；运行时值 9 被截断成 1。
	value := 9
	f.kind = u8(value)
	testing.expect_value(t, f.kind, 0) // FILL_ME_IN
}

// 公案 2：SOA（Structure of Arrays）。数据按字段分列存放，遍历某一列时
// 缓存友好；语法上仍像 AOS 一样访问。比较地址可以确认两种视图共享数据。
Vec3 :: struct {
	x, y, z: f32,
}

@(test)
test_soa :: proc(t: ^testing.T) {
	points: #soa[3]Vec3
	points[0] = {1, 2, 3}
	points.x[1] = 4
	points[1].y = 5
	points[1].z = 6

	testing.expect_value(t, points[0], Vec3{0, 0, 0}) // FILL_ME_IN
	testing.expect_value(t, points[1], Vec3{0, 0, 0}) // FILL_ME_IN
	testing.expect(t, &points[0].x != &points.x[0]) // FILL_ME_IN

	view: #soa[]Vec3 = points[:]
	testing.expect_value(t, len(view), 0) // FILL_ME_IN

	xs := []i32{1, 2, 3}
	ys := []f32{1.5, 2.5, 3.5}
	zipped := soa_zip(a = xs, b = ys)
	testing.expect_value(t, len(zipped), 0) // FILL_ME_IN
	testing.expect_value(t, zipped[1].a, 0) // FILL_ME_IN
	testing.expect_value(t, zipped[1].b, 0.0) // FILL_ME_IN

	a, b := soa_unzip(zipped)
	expect_slice(t, a, []i32{0}) // FILL_ME_IN
	expect_slice(t, b, []f32{0}) // FILL_ME_IN

	dynamic_points: #soa[dynamic]Vec3
	defer delete(dynamic_points)
	append(&dynamic_points, Vec3{1, 2, 3}, Vec3{4, 5, 6})
	testing.expect_value(t, len(dynamic_points), 0) // FILL_ME_IN
	testing.expect_value(t, dynamic_points[1].z, 0) // FILL_ME_IN
}

// 公案 3：matrix 类型。矩阵字面量按行书写，内部默认列主序；乘法、转置、
// Hadamard 积与 flatten 都是内建或 base:intrinsics 操作。
@(test)
test_matrices :: proc(t: ^testing.T) {
	a := matrix[2, 3]f32{
		1, 2, 3,
		4, 5, 6,
	}
	b := matrix[3, 2]f32{
		7, 8,
		9, 10,
		11, 12,
	}

	product := a * b
	testing.expect_value(t, product[0, 0], 0.0) // FILL_ME_IN
	testing.expect_value(t, product[0, 1], 0.0) // FILL_ME_IN
	testing.expect_value(t, product[1, 0], 0.0) // FILL_ME_IN
	testing.expect_value(t, product[1, 1], 0.0) // FILL_ME_IN

	transposed := intrinsics.transpose(a)
	#assert(type_of(transposed) == matrix[3, 2]f32)
	testing.expect_value(t, transposed[0, 1], 0.0) // FILL_ME_IN

	flattened := intrinsics.matrix_flatten(a)
	testing.expect_value(t, flattened, [6]f32{0, 0, 0, 0, 0, 0}) // FILL_ME_IN

	squared := intrinsics.hadamard_product(product, product)
	testing.expect_value(t, squared[0, 0], 0.0) // FILL_ME_IN
	testing.expect_value(t, squared[1, 1], 0.0) // FILL_ME_IN
}

// 公案 4：SIMD 向量。运算是逐 lane 的；标量会广播；不能直接索引 lane，
// 要用 extract / replace / to_array。
@(test)
test_simd :: proc(t: ^testing.T) {
	a := #simd[4]f32{1, 2, 3, 4}
	b: #simd[4]f32 = 10
	c := a * b + a

	testing.expect_value(t, simd.extract(c, 2), 0.0) // FILL_ME_IN
	testing.expect_value(t, simd.to_array(c), [4]f32{0, 0, 0, 0}) // FILL_ME_IN
	testing.expect_value(t, simd.reduce_add_ordered(c), 0.0) // FILL_ME_IN

	mask := simd.lanes_lt(a, 3)
	selected := simd.select(mask, a, b)
	testing.expect_value(t, simd.to_array(selected), [4]f32{0, 0, 0, 0}) // FILL_ME_IN

	replaced := simd.replace(a, 0, 99)
	testing.expect_value(t, simd.extract(replaced, 0), 0.0) // FILL_ME_IN
	testing.expect_value(t, simd.extract(a, 0), 0.0) // FILL_ME_IN
}

// 公案 5：内建复数与四元数。它们支持算术、比较、共轭和模长，适合图形、
// 信号处理和物理。
@(test)
test_complex_and_quaternion :: proc(t: ^testing.T) {
	c := complex128(3 + 4i)
	testing.expect_value(t, real(c), 0.0) // FILL_ME_IN
	testing.expect_value(t, imag(c), 0.0) // FILL_ME_IN
	testing.expect_value(t, abs(c), 0.0) // FILL_ME_IN
	testing.expect_value(t, conj(c), complex128(0)) // FILL_ME_IN

	q: quaternion128 = 1 + 2i + 3j + 4k
	testing.expect_value(t, q.w, 0.0) // FILL_ME_IN
	testing.expect_value(t, q.x, 0.0) // FILL_ME_IN
	testing.expect_value(t, q.y, 0.0) // FILL_ME_IN
	testing.expect_value(t, q.z, 0.0) // FILL_ME_IN
	testing.expect_value(t, q.xyz, [3]f32{0, 0, 0}) // FILL_ME_IN

	sum := q + q
	testing.expect_value(t, sum.w, 0.0) // FILL_ME_IN
	testing.expect_value(t, sum.z, 0.0) // FILL_ME_IN
}
