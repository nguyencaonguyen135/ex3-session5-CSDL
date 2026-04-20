/* =========================================================
   MỤC TIÊU:
   Khi có đơn hàng mới → tìm danh sách tài xế phù hợp nhất.

   Điều kiện bắt buộc:
   1. status = 'AVAILABLE'
   2. trust_score >= min_trust_score (từ config)
   3. Ưu tiên tài xế gần nhất (distance_km ASC)
   4. Nếu cùng khoảng cách → ưu tiên trust_score cao hơn (DESC)

   BẪY DỮ LIỆU:
   Admin có thể nhập nhầm min_trust_score = số âm.
   Nếu không kiểm tra → mọi tài xế đều đạt điều kiện.
   ========================================================= */

/*
Input từ hệ thống:
    min_trust_score_from_config

Quy tắc hệ thống:
    trust_score hợp lệ: 0 → 100
    Giá trị mặc định an toàn: 80

Pseudo-code backend trước khi gọi SQL:
-----------------------------------------------------------
DEFAULT_MIN_TRUST = 80

IF min_trust_score_from_config IS NULL THEN
    min_trust_score = DEFAULT_MIN_TRUST

ELSE IF min_trust_score_from_config < 0 THEN
    min_trust_score = DEFAULT_MIN_TRUST
    LOG "Invalid config: trust_score < 0"

ELSE IF min_trust_score_from_config > 100 THEN
    min_trust_score = 100
    LOG "Invalid config: trust_score > 100"

ELSE
    min_trust_score = min_trust_score_from_config
-----------------------------------------------------------

=> Sau bước này hệ thống đảm bảo:
   min_trust_score luôn nằm trong [0..100]
   → An toàn trước khi gọi database.
*/
SELECT
    driver_id,
    driver_name,
    status,
    trust_score,
    distance_km
FROM Drivers
WHERE 
    status = 'AVAILABLE'
    AND trust_score >= min_trust_score
/*
SQL ORDER BY sẽ hoạt động theo thứ tự từ trái → phải:

Bước 1: distance_km ASC
        → tài xế gần quán nhất lên đầu danh sách

Bước 2: trust_score DESC
        → nếu có nhiều tài xế cùng khoảng cách,
           ai uy tín cao hơn sẽ đứng trên
*/

ORDER BY 
    distance_km ASC,     -- tiêu chí chính: gần nhất
    trust_score DESC;    -- tie-breaker: uy tín cao hơn

/*
1. Không bao giờ tin dữ liệu từ config/Admin
   → luôn validate trước khi query.

2. Multi sorting luôn viết:
      ORDER BY tiêu chí chính,
               tiêu chí phá hòa

3. Logic chuẩn Driver Matching:
      FILTER → SORT → PICK TOP 1
*/