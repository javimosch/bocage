import json, struct, sys
def check(path):
    b = open(path, "rb").read()
    magic, ver, length = struct.unpack("<III", b[:12])
    assert magic == 0x46546C67 and ver == 2 and length == len(b), "header"
    jl, jt = struct.unpack("<II", b[12:20]); assert jt == 0x4E4F534A and jl % 4 == 0, "json chunk"
    j = json.loads(b[20:20 + jl])
    bo = 20 + jl; bl, bt = struct.unpack("<II", b[bo:bo + 8]); assert bt == 0x004E4942, "bin chunk"
    assert bl == j["buffers"][0]["byteLength"] == len(b) - bo - 8, "buffer length"
    n = j["accessors"][0]["count"]; assert n >= 3 and n % 3 == 0 and bl == n * 44, "count"
    mn, mx = j["accessors"][0]["min"], j["accessors"][0]["max"]
    data = b[bo + 8:]
    ys = [struct.unpack_from("<f", data, i * 44 + 4)[0] for i in range(n)]
    assert abs(min(ys) - mn[1]) < 1e-4 and abs(max(ys) - mx[1]) < 1e-4, "min/max"
    for i in range(0, n, max(1, n // 200)):
        f = struct.unpack_from("<11f", data, i * 44)
        assert all(abs(v) < 1e5 for v in f), "finite"
        assert abs((f[3] ** 2 + f[4] ** 2 + f[5] ** 2) ** .5 - 1) < 1e-3, "unit normal"
        assert 0 <= f[9] <= 1, "wind weight"
        assert all(0 <= v <= 1.0001 for v in f[6:9]), "colour"
    return n // 3, mn, mx
if __name__ == "__main__":
    for p in sys.argv[1:]:
        check(p)
