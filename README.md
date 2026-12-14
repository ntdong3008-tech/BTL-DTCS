# EE4331 — Điều khiển và Thiết kế Điện tử công suất (2026.1)

Workspace học tập và thực hiện **Bài tập lớn Đề 35 — Thiết kế hệ thống điều khiển bộ biến đổi PFC kiểu Boost sử dụng bộ bù loại 2 (định hướng điều khiển số)**, nhóm 7 (Nghiêm Trọng Đông & Nguyễn Quang Minh), GVHD: TS. Vũ Hoàng Phương.

---

## 1. Cấu trúc thư mục

```text
Điều khiển và Thiết kế ĐTCS/
├── AGENT.md                        # Quy tắc làm việc chống vibecode & checklist góc nhìn thầy Phương
├── context.md                      # Hồ sơ sống BTL Đề 35 (yêu cầu, góp ý trên lớp, thông số chốt, tiến độ)
├── README.md                       # Bản đồ nhanh toàn workspace
│
├── 01_BTL_De35_PFC_Boost/          # Khu làm việc chính (làm lại từ đầu)
│   ├── 01_De_bai_va_Ghi_chu/       # Đề 2026.1, vở ghi PDF, Excel nhận xét nhóm, Anh_ghi_chep_lop/
│   ├── 02_Tinh_toan_MATLAB/        # Script .m tự viết (mạch lực, mô hình hóa, bộ bù Type-2, Tustin)
│   ├── 03_Mo_phong_Simulink/       # Mô hình .slx tự dựng (nguyên lý & điều khiển số)
│   └── 04_Slide_Bao_cao/           # Slide HUST RED 16:9 chính thức của Nhóm 7
│
├── 02_Tai_lieu_Chinh/              # Nguồn chuẩn của môn học (chỉ đọc)
│   ├── 01_Slide_EE4331/            # Control_PFC.pdf, Control of DC_DC.pdf, Control of DC_AC.pdf
│   ├── 02_Giao_trinh_HUST/         # Giáo trình TKĐK ĐTCS (Trần Trọng Minh – Vũ Hoàng Phương) + bản split
│   ├── 03_Slide_mau_Nhom8/         # Slide mẫu khóa trước (Boost PFC điều khiển số)
│   └── 04_Thay_Phuong/             # Kho tài liệu thầy gửi (PFC_TKDTCS.slx, Power Circuit, Digital control...)
│
├── 03_Tai_lieu_Tham_khao/          # Tài liệu tham khảo bổ trợ & lưu trữ môn học cũ
│   ├── Sach_va_Chuyen_de/          # Erickson, Rashid, chuyên đề DAB, Gate Driver, FOC
│   ├── Thay_Kien_Trung/            # Slide & tài liệu ôn thi thầy Kiên Trung
│   └── Nam_cu_va_Bo_tro/           # BTL khóa trước (Flyback...), slide Boost 2025, simulation cũ
│
└── 99_Archive/                     # Đồ cũ/vibecode từ T10–T11/2026 (KHÔNG dùng làm nguồn thiết kế)
    ├── scripts_py/                 # Toàn bộ 21 script .py cũ (root_py, baocao_10_11_py)
    ├── vibecode_outputs/           # Báo cáo 10_11_2026, slide Nhóm 7 cũ, .slx/.m/.md/.asc cũ
    ├── hoc_lieu_gen/               # Học liệu tự gen trước đây
    ├── temp_images/                # Ảnh tạm tách từ slide/PDF
    └── tieng_nhat_bi_lan/          # Thư mục Tieng_Nhat bị lẫn trước đây
```

---

## 2. Lối tắt các tài liệu cốt lõi

| Tài liệu | Mục đích | Đường dẫn |
|---|---|---|
| Đề bài BTL 2026.1 (Đề 35) | Thông số & cấu trúc slide bắt buộc | `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/BÀI TẬP THIẾT KẾ ĐIỆN TỬ CÔNG SUẤT_2026_1.docx` |
| Vở ghi & nhận xét thầy | Ghi chép bài giảng + tr.14–18 nhận xét | `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/Ghi chép điều khiển điện tử công suất.pdf` |
| Bảng lịch & nhận xét nhóm | Soi lỗi hay gặp & lịch báo cáo | `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/173666-EE4331.xlsx` |
| 4 ảnh ghi chép lớp | Tustin, ngoại vi VĐK, PFC, PLL | `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/Anh_ghi_chep_lop/` |
| Slide bài giảng PFC | Công thức & cấu trúc chuẩn EE4331 | `02_Tai_lieu_Chinh/01_Slide_EE4331/Control_PFC.pdf` |
| Giáo trình HUST | Cơ sở mô hình hóa & thiết kế ĐK | `02_Tai_lieu_Chinh/02_Giao_trinh_HUST/TKDK_DTCS_TranTrongMinh_VuHoangPhuong_editing_2020.pdf` |
| Mô phỏng mẫu PFC | Tham chiếu dựng Simulink | `02_Tai_lieu_Chinh/04_Thay_Phuong/Sample simulation/PFC_TKDTCS.slx` |
| Slide mẫu Nhóm 8 | Tham khảo cách trình bày Boost PFC số | `02_Tai_lieu_Chinh/03_Slide_mau_Nhom8/Nhóm 8 Thiết kế hệ thống điều khiển bộ biến đổi PFC kiểu Boost_Điều khiển số.pptx` |

---

## 3. Quy ước đặt tên file làm việc mới

Trong `01_BTL_De35_PFC_Boost/`, dùng quy ước:

`YYMMDD_TenNganGon_vN.{m|slx|pptx}`

Ví dụ:
- `261208_MachLuc_LC_v1.m`
- `261209_BoostPFC_NguyenLy_v1.slx`
- `261212_Nhom7_De35_BoostPFC_v1.pptx`
