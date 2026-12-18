#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="215"
SKILL_SLUG="rtl-drop-shipping-fulfillment-sla"
REPO_URL="https://github.com/vbc-official/rtl-drop-shipping-fulfillment-sla.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh sách NCC Dropship" "Năng lực đóng gói hàng ngày, giờ cắt đơn (Cut-off time), kho xuất phát hàng và chính sách bảo hành/đổi trả."
  printf '  - %s: %s\n' "Dữ liệu đơn hàng & Mã vận đơn" "Luồng chuyển tiếp thông tin đơn hàng (đơn vị vận chuyển, mã vận đơn PDF nếu là đơn sàn TMĐT) cho NCC."
  printf '  - %s: %s\n' "Cam kết mức dịch vụ (SLA)" "Thời gian tối đa từ lúc nhận đơn đến lúc bàn giao bưu cục (ví dụ trong 24h), tỷ lệ hủy đơn tối đa và quy định đóng gói thương hiệu (Blind Shipping)."
  printf '  - %s: %s\n' "Cơ chế đối soát công nợ" "Chu kỳ đối soát đơn thành công/hoàn hàng và phương thức thanh toán giữa doanh nghiệp và NCC Dropship."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Mẫu Hợp đồng hợp tác Dropshipping kèm Phụ lục cam kết SLA và Điều khoản Blind Shipping."
  printf '%s\n' "2. [ ] Quy trình luồng xử lý đơn hàng, đẩy vận đơn và cảnh báo quá hạn SLA hàng ngày."
  printf '%s\n' "3. [ ] Bảng theo dõi hiệu suất (SLA Scorecard) và đối soát công nợ định kỳ với NCC Dropship."
  printf '%s\n' "4. [ ] Quy trình xử lý đổi trả, khiếu nại và phân định trách nhiệm cước hoàn hàng."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
