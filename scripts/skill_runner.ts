import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
