// Laravel mengirim kolom decimal sebagai string ("88.00") dan boolean MySQL mentah sebagai 0/1 —
// helper ini menormalkannya supaya parsing tidak gagal cast (kolom nilai/rekomendasi dsb).
num jsonNum(dynamic v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);
num? jsonNumOrNull(dynamic v) => v == null ? null : jsonNum(v);
bool jsonBool(dynamic v) => v is bool ? v : (v == 1 || v == '1' || v == 'true');
