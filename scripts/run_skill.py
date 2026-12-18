#!/usr/bin/env python3
"""Python runner and input validator for rtl-drop-shipping-fulfillment-sla."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "215",
  "slug": "rtl-drop-shipping-fulfillment-sla",
  "title": "Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp",
  "description": "Thiết lập quy trình vận hành mô hình Dropshipping (bán hàng không qua kho trung gian, NCC giao thẳng cho khách), quản lý luồng đơn hàng, đồng bộ tồn kho ảo và kiểm soát SLA đóng gói/giao hàng của nhà cung cấp.",
  "category": "Bán lẻ, POS, Kho vận & Chuỗi cung ứng",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Danh sách NCC Dropship",
      "detail": "Năng lực đóng gói hàng ngày, giờ cắt đơn (Cut-off time), kho xuất phát hàng và chính sách bảo hành/đổi trả."
    },
    {
      "field": "Dữ liệu đơn hàng & Mã vận đơn",
      "detail": "Luồng chuyển tiếp thông tin đơn hàng (đơn vị vận chuyển, mã vận đơn PDF nếu là đơn sàn TMĐT) cho NCC."
    },
    {
      "field": "Cam kết mức dịch vụ (SLA)",
      "detail": "Thời gian tối đa từ lúc nhận đơn đến lúc bàn giao bưu cục (ví dụ trong 24h), tỷ lệ hủy đơn tối đa và quy định đóng gói thương hiệu (Blind Shipping)."
    },
    {
      "field": "Cơ chế đối soát công nợ",
      "detail": "Chu kỳ đối soát đơn thành công/hoàn hàng và phương thức thanh toán giữa doanh nghiệp và NCC Dropship."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Ký thỏa thuận SLA và quy chuẩn đóng gói (Blind Shipping)",
      "actions": [
        "Ký hợp đồng Dropship quy định rõ: Cut-off time nhận đơn trong ngày (ví dụ 14h00), thời gian bàn giao vận chuyển tối đa (SLA 24h), và mức phạt nếu trễ SLA hoặc hết hàng đột xuất.",
        "Yêu cầu NCC thực hiện Blind Shipping: sử dụng bao bì trung tính hoặc bao bì của doanh nghiệp, tuyệt đối không chèn tờ rơi, hotline hoặc bảng giá gốc của NCC vào gói hàng."
      ]
    },
    {
      "stepTitle": "Thiết lập luồng đồng bộ tồn kho ảo và đẩy đơn tự động",
      "actions": [
        "Nhận file cập nhật tồn kho hàng ngày (hoặc qua API/Google Sheets chia sẻ) từ NCC và cài đặt Buffer Stock cao hơn hàng kho nhà (ví dụ >= 5-10 sản phẩm) để phòng NCC bán hết cho khách khác.",
        "Tự động đẩy thông tin đơn hàng (SKU, số lượng, phiếu in vận đơn) sang cổng thông tin hoặc nhóm xử lý của NCC ngay khi đơn được xác nhận."
      ]
    },
    {
      "stepTitle": "Giám sát SLA bàn giao vận chuyển hàng ngày",
      "actions": [
        "Theo dõi trạng thái 'Đã bàn giao cho ĐVVC' (Picked up) trên hệ thống trước giờ Cut-off hoặc mốc SLA 24h.",
        "Gửi cảnh báo tự động cho NCC đối với các đơn quá 12-18h chưa có trạng thái lấy hàng để kịp thời xử lý trước khi bị sàn TMĐT hủy tự động."
      ]
    },
    {
      "stepTitle": "Quản lý hàng hoàn, khiếu nại và bảo hành",
      "actions": [
        "Quy định rõ địa chỉ nhận hàng hoàn (về thẳng kho NCC hay về kho doanh nghiệp) và quy trình NCC quay video mở hàng hoàn để đối soát.",
        "Xác định trách nhiệm chi phí ship 2 chiều: nếu hoàn do lỗi NCC (giao sai, thiếu, hàng lỗi) thì NCC chịu 100% cước phí và phạt hợp đồng."
      ]
    },
    {
      "stepTitle": "Đối soát đơn giao thành công và thanh toán công nợ Dropship",
      "actions": [
        "Cuối kỳ (tuần/tháng), xuất danh sách các đơn đã ở trạng thái 'Giao thành công' (và hết hạn đổi trả) để tính tiền hàng phải trả cho NCC.",
        "Cấn trừ các khoản phạt vi phạm SLA, phí hoàn do lỗi NCC (nếu có), nhận hóa đơn GTGT đầu vào từ NCC và thực hiện thanh toán."
      ]
    }
  ],
  "rules": [
    "Tỷ lệ giao hàng đúng SLA (On-time Dispatch Rate) = (Số đơn NCC bàn giao ĐVVC trong khung SLA cam kết / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng yêu cầu >= 98%.",
    "Tỷ lệ hủy đơn do hết hàng NCC (Dropship Stockout Rate) = (Số đơn phải hủy do NCC báo hết hàng / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng tối đa <= 1%.",
    "Quy tắc Chống lộ nguồn (Blind Shipping Rule): 0% tài liệu quảng cáo, tem nhãn giá gốc hoặc thông tin liên hệ của NCC được phép xuất hiện trong kiện hàng gửi khách."
  ],
  "pitfalls": [
    "Không đồng bộ tồn kho kịp thời với NCC dẫn đến khách đặt hàng xong nhưng NCC báo hết hàng, làm tăng tỷ lệ hủy đơn và mất uy tín.",
    "NCC tự ý bỏ card visit/tờ rơi giá rẻ vào trong hộp hàng để lôi kéo khách hàng cuối mua trực tiếp vào lần sau.",
    "Không có cơ chế giữ tiền đối soát (Escrow/Công nợ trả sau) khiến khi phát sinh hàng hoàn hoặc hàng lỗi, doanh nghiệp không thu hồi được tiền từ NCC."
  ],
  "checklist": [
    "Mẫu Hợp đồng hợp tác Dropshipping kèm Phụ lục cam kết SLA và Điều khoản Blind Shipping.",
    "Quy trình luồng xử lý đơn hàng, đẩy vận đơn và cảnh báo quá hạn SLA hàng ngày.",
    "Bảng theo dõi hiệu suất (SLA Scorecard) và đối soát công nợ định kỳ với NCC Dropship.",
    "Quy trình xử lý đổi trả, khiếu nại và phân định trách nhiệm cước hoàn hàng."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
