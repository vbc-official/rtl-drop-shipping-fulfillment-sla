<#
.SYNOPSIS
PowerShell runner for standalone skill repository rtl-drop-shipping-fulfillment-sla.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/rtl-drop-shipping-fulfillment-sla'
)

$ErrorActionPreference = 'Stop'
$SkillId = '215'
$SkillSlug = 'rtl-drop-shipping-fulfillment-sla'
$RepoUrl = 'https://github.com/vbc-official/rtl-drop-shipping-fulfillment-sla.git'

$RequiredInputs = @(
    @{ Field = 'Danh sách NCC Dropship'; Detail = 'Năng lực đóng gói hàng ngày, giờ cắt đơn (Cut-off time), kho xuất phát hàng và chính sách bảo hành/đổi trả.' },
    @{ Field = 'Dữ liệu đơn hàng & Mã vận đơn'; Detail = 'Luồng chuyển tiếp thông tin đơn hàng (đơn vị vận chuyển, mã vận đơn PDF nếu là đơn sàn TMĐT) cho NCC.' },
    @{ Field = 'Cam kết mức dịch vụ (SLA)'; Detail = 'Thời gian tối đa từ lúc nhận đơn đến lúc bàn giao bưu cục (ví dụ trong 24h), tỷ lệ hủy đơn tối đa và quy định đóng gói thương hiệu (Blind Shipping).' },
    @{ Field = 'Cơ chế đối soát công nợ'; Detail = 'Chu kỳ đối soát đơn thành công/hoàn hàng và phương thức thanh toán giữa doanh nghiệp và NCC Dropship.' }
)
$Checklist = @(
    'Mẫu Hợp đồng hợp tác Dropshipping kèm Phụ lục cam kết SLA và Điều khoản Blind Shipping.',
    'Quy trình luồng xử lý đơn hàng, đẩy vận đơn và cảnh báo quá hạn SLA hàng ngày.',
    'Bảng theo dõi hiệu suất (SLA Scorecard) và đối soát công nợ định kỳ với NCC Dropship.',
    'Quy trình xử lý đổi trả, khiếu nại và phân định trách nhiệm cước hoàn hàng.'
)

$WorkflowSteps = @(
    @{ Step = 'Ký thỏa thuận SLA và quy chuẩn đóng gói (Blind Shipping)'; Actions = @('Ký hợp đồng Dropship quy định rõ: Cut-off time nhận đơn trong ngày (ví dụ 14h00), thời gian bàn giao vận chuyển tối đa (SLA 24h), và mức phạt nếu trễ SLA hoặc hết hàng đột xuất.', 'Yêu cầu NCC thực hiện Blind Shipping: sử dụng bao bì trung tính hoặc bao bì của doanh nghiệp, tuyệt đối không chèn tờ rơi, hotline hoặc bảng giá gốc của NCC vào gói hàng.') },
    @{ Step = 'Thiết lập luồng đồng bộ tồn kho ảo và đẩy đơn tự động'; Actions = @('Nhận file cập nhật tồn kho hàng ngày (hoặc qua API/Google Sheets chia sẻ) từ NCC và cài đặt Buffer Stock cao hơn hàng kho nhà (ví dụ >= 5-10 sản phẩm) để phòng NCC bán hết cho khách khác.', 'Tự động đẩy thông tin đơn hàng (SKU, số lượng, phiếu in vận đơn) sang cổng thông tin hoặc nhóm xử lý của NCC ngay khi đơn được xác nhận.') },
    @{ Step = 'Giám sát SLA bàn giao vận chuyển hàng ngày'; Actions = @('Theo dõi trạng thái ''Đã bàn giao cho ĐVVC'' (Picked up) trên hệ thống trước giờ Cut-off hoặc mốc SLA 24h.', 'Gửi cảnh báo tự động cho NCC đối với các đơn quá 12-18h chưa có trạng thái lấy hàng để kịp thời xử lý trước khi bị sàn TMĐT hủy tự động.') },
    @{ Step = 'Quản lý hàng hoàn, khiếu nại và bảo hành'; Actions = @('Quy định rõ địa chỉ nhận hàng hoàn (về thẳng kho NCC hay về kho doanh nghiệp) và quy trình NCC quay video mở hàng hoàn để đối soát.', 'Xác định trách nhiệm chi phí ship 2 chiều: nếu hoàn do lỗi NCC (giao sai, thiếu, hàng lỗi) thì NCC chịu 100% cước phí và phạt hợp đồng.') },
    @{ Step = 'Đối soát đơn giao thành công và thanh toán công nợ Dropship'; Actions = @('Cuối kỳ (tuần/tháng), xuất danh sách các đơn đã ở trạng thái ''Giao thành công'' (và hết hạn đổi trả) để tính tiền hàng phải trả cho NCC.', 'Cấn trừ các khoản phạt vi phạm SLA, phí hoàn do lỗi NCC (nếu có), nhận hóa đơn GTGT đầu vào từ NCC và thực hiện thanh toán.') }
)
$Rules = @(
    'Tỷ lệ giao hàng đúng SLA (On-time Dispatch Rate) = (Số đơn NCC bàn giao ĐVVC trong khung SLA cam kết / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng yêu cầu >= 98%.',
    'Tỷ lệ hủy đơn do hết hàng NCC (Dropship Stockout Rate) = (Số đơn phải hủy do NCC báo hết hàng / Tổng số đơn chuyển cho NCC) * 100%. Ngưỡng tối đa <= 1%.',
    'Quy tắc Chống lộ nguồn (Blind Shipping Rule): 0% tài liệu quảng cáo, tem nhãn giá gốc hoặc thông tin liên hệ của NCC được phép xuất hiện trong kiện hàng gửi khách.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Vận hành mô hình Dropshipping và kiểm soát SLA giao hàng nhà cung cấp'
            Category = 'Bán lẻ, POS, Kho vận & Chuỗi cung ứng'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
