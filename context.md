# context.md — Hồ sơ sống BTL Đề 35 (Nhóm 7 – EE4331)

## 1. Thông tin hành chính & Lịch trình

- **Học phần:** `EE4331` — Điều khiển và Thiết kế Điện tử công suất (Học kỳ `2026.1`)
- **Giảng viên hướng dẫn:** TS. Vũ Hoàng Phương
- **Nhóm thực hiện (Nhóm 7):**
  - `20232001` — Nghiêm Trọng Đông
  - `20232193` — Nguyễn Quang Minh
- **Đề tài:** **Bài 35** — Thiết kế hệ thống điều khiển bộ biến đổi PFC kiểu Boost sử dụng **bộ bù loại 2 (Type-2 Compensator)**, định hướng **Điều khiển số**.
- **Lịch báo cáo (theo `173666-EE4331.xlsx`):**
  - Lần 1: `20/10/2026 – 27/10/2026` *(đã qua)*.
  - **Báo cáo đánh giá:** Dự kiến **tuần sau** (tính từ mốc `08/12/2026`), thời lượng **30 phút cả hỏi đáp**.
- **Nhóm liên quan tham khảo:** Nhóm 6 (Đề 34 – Boost PFC dùng PI), Nhóm 11 (Đề 33 – Totem-Pole PFC), và slide mẫu khóa trước tại `02_Tai_lieu_Chinh/03_Slide_mau_Nhom8/`.

---

## 2. Yêu cầu Đề 35 nguyên văn

Trích từ `01_BTL_De35_PFC_Boost/01_De_bai_va_Ghi_chu/BÀI TẬP THIẾT KẾ ĐIỆN TỬ CÔNG SUẤT_2026_1.docx`:

- **Đối tượng & tham số thiết kế:**
  - Bộ biến đổi **PFC kiểu Boost**
  - Điện áp ra: $V_o = 400\text{ VDC}$
  - Công suất: $P = 1\text{ kW}$
  - Điện áp lưới: $220\text{ V} \pm 10\% \,/\, 50\text{ Hz} \pm 1\%$
- **Nội dung thiết kế:** Mô hình hóa, cấu trúc điều khiển và cách thức tính toán bộ điều chỉnh **dòng điện** và **điện áp** sử dụng **bộ bù loại 2**.
- **Mô phỏng cấu trúc điều khiển:**
  - Tải đầu ra thay đổi
  - Lưới điện thay đổi
  - Nhận xét kết quả mô phỏng
- **Định hướng triển khai & nộp bài:**
  - Thiết kế cấu trúc điều khiển định hướng **số**, mô phỏng kiểm chứng và so sánh với kết quả mô phỏng nguyên lý ở mục trước.
  - Trình bày dưới dạng Slide mẫu **HUST RED 16:9** (đúng cấu trúc 7 mục + Phụ lục của đề).

---

## 3. Tóm tắt góp ý trực tiếp của Thầy Vũ Hoàng Phương trên lớp

*(Trích từ `Ghi chép điều khiển điện tử công suất.pdf` trang 14–18 và 4 ảnh ghi chép lớp trong `Anh_ghi_chep_lop/`)*

- **Mục tiêu & đối tượng:** Xác định rõ mục tiêu PFC ($PF \approx 1$, $THD_i$ đạt chuẩn); không đặt cuộn $L$ trên nguồn lưới trước cầu chỉnh lưu nếu không xét trong mô hình; vẽ rõ sơ đồ hàm truyền đạt và vòng kín tổng thể.
- **Mạch lực:** Tính và chọn phần tử thụ động $L, C$ có căn cứ đồ thị/đặc tính và TLTK (**không** tính toán chọn van bán dẫn).
- **Nguồn lưới không lý tưởng & PLL:** Bắt buộc xét trường hợp lưới không lý tưởng (biên độ thay đổi và có méo sóng hài bậc lẻ $\omega = \omega_1 + \sum_{k=3}^{\infty} \omega_k$), từ đó vận dụng **vòng khóa pha PLL** thay vì giả định lưới sin chuẩn.
- **Cơ sở chọn bộ bù:** Phải lý giải rõ vì sao chọn độ dự trữ pha (PM), độ dự trữ biên (GM) và mối liên hệ với đáp ứng quá độ (overshoot, $t_{\text{quá độ}}$, $t_{\text{xác lập}}$).
- **Thiết kế điều khiển số:**
  - Nêu tên cụ thể dòng vi điều khiển/DSP và tài nguyên (`ADC`, `PWM`, `CMPSS`).
  - Xác định dải đo mạch đo dựa trên thông số đề bài ($H_i, H_v$) và hệ số PWM ($K_d$).
  - Phân biệt rõ 2 tần số trích mẫu vòng dòng và vòng áp, kiểu dữ liệu (`unsigned integer` / `float`), xấp xỉ Tustin ($s = \frac{2}{T_s}\frac{z-1}{z+1}$), và mô phỏng thể hiện quá trình trích mẫu/xung nhịp để so sánh trực tiếp với mô phỏng nguyên lý.

---

## 4. Bản đồ năng lực hiện tại (Trạng thái kiểm soát của người thực hiện)

> **Nguyên tắc:** Chỉ tích `[x]` và chuyển lên Mức 1 khi **chính người thực hiện xác nhận** đã tự hiểu, tự suy luận và giải thích lại được. (Cập nhật ngày `13/12/2026`.)

### Mức 1 — ĐÃ NẮM CHẮC (Self-Verified)
- [x] Nền tảng mạch lực DC-DC (đang làm Đồ án 2 về bộ biến đổi DAB bên `D:\MECS Lab\context.md`).
- [x] Đọc được ở mức cơ bản hình dạng đồ thị Bode (biên độ/pha theo tần số).
- [x] Nắm được khung các bước đầu của mô hình hóa không gian trạng thái trung bình: phân tích từng trạng thái đóng cắt → viết KVL/KCL → gộp trung bình theo phương trình $v_L$ và $i_C$.
- [x] Nhận biết được mạch Buck không cần tuyến tính hóa tín hiệu nhỏ (mô hình trung bình đã tuyến tính sẵn), khác với các mạch phi tuyến như Boost / Boost PFC.
- [x] **Ý nghĩa vật lý của Độ dự trữ pha (PM) và Độ dự trữ biên (GM):** Nắm rõ mối liên hệ giữa PM ($30^\circ\text{–}60^\circ$), GM với ổn định ($|G_{\text{hở}}|=1$, $\angle G_{\text{hở}}=-180^\circ$), đáp ứng quá độ ($\zeta \approx PM/100$, overshoot, $t_{\text{quá độ}}$), và lý do chọn $f_c$ làm ranh giới bám/lọc và điểm đặt đỉnh bù pha.
- [x] **Mục đích vẽ đồ thị Bode & tổng hợp bộ bù loại 2:** Đọc được Bode vòng hở $G_{\text{hở}} = G_c G$ trên 3 dải tần, 4 mảnh ghép bộ bù loại 2 ($1/s, f_z, f_p, K_c$) và tự thực hiện được quy trình 6 bước tổng hợp cho vòng dòng → vòng áp.

### Mức 2 — ĐANG HIỂU SƠ BỘ / CÁC ĐIỂM VƯỚNG CẦN GỠ TẬN GỐC
- [ ] **Cơ sở của bước lấy trung bình ($v_L, i_C$):** Chỉnh rõ hiểu nhầm "giá trị không đổi trong 1 chu kỳ" → bản chất đúng là *xấp xỉ gợn sóng nhỏ* ($\Delta i_L, \Delta v_C$ nhỏ trong $T_s$) và ở xác lập thì *giá trị trung bình* $\langle v_L \rangle = 0, \langle i_C \rangle = 0$ (cân bằng Volt-giây / Ampe-giây).
- [ ] **Bản chất các hàm truyền tín hiệu nhỏ & quy ước ký hiệu:** Phân biệt rõ quy ước $G_{\text{ra-vào}}$ ($G_{vd} = \hat{v}_o/\hat{d}$, $G_{id} = \hat{i}_L/\hat{d}$, $G_{vg} = \hat{v}_o/\hat{v}_g$, $G_{vi} = \hat{v}_o/\hat{i}_L$, không nhầm $G_{vd}$ với $G_{dv}$); hiểu **tại sao phải tìm từng hàm truyền $G$** và dùng từng hàm truyền ở khâu nào trong vòng điều khiển.
- [ ] **Điều khiển số (`STM32F103C8T6`, ECEN 5807 Design #2):** Đã đi qua toàn bộ chuỗi chọn MCU (`72 MHz` Cortex-M3 không FPU $\Rightarrow$ triển khai số chấm cố định `Q15/int32`, `ADC` 12-bit $0\text{–}3.3\text{ V}$, `TIM1` `72 MHz` Center-aligned, chân `BKIN` quá dòng), dải đo ($H_v = 8.19, H_i = 204.75, H_{us} = 5.11875$), DPWM Up-Down (`ARR = 360`, $K_d = 1/360$, `CCR` $\in [4, 342]$), 2 tần số trích mẫu ($T_{s,i} = 10\,\mu\text{s}, T_{s,v} = 200\,\mu\text{s}$), trễ tính toán $t_{d1} = 2.5\,\mu\text{s}$, chuẩn dữ liệu (`uint16` ↔ `Q15/float`), hiệu chỉnh ngoại vi & gián đoạn hóa Tustin ($G_c(s) \to G_c(z)$); chờ tự vấn/giải thích lại khi ôn slide để nâng lên Mức 1. *(Ghi chú: `PFC_BU2_Digital.slx` trên `powerlib` hiện chạy mô hình đối chiếu ban đầu `F28379D`; bản `STM32F103C8T6` chuẩn nhóm đã bàn giao cho Minh nâng cấp trên R2025b.)*

### Mức 3 — CHƯA NẮM (Cần dẫn từ gốc khi bước vào chặng tương ứng)
*(Không còn mục chưa tiếp cận.)*

---

## 5. Trạng thái thiết kế hiện tại (Làm lại từ đầu — Clean Slate)

> **Lưu ý:** Toàn bộ số liệu và mô hình cũ đã đưa vào `99_Archive/`. Bảng dưới đây chỉ ghi nhận thông số đã tự tính và kiểm chứng lại từ đầu.

| Hạng mục | Giá trị chốt | Căn cứ / Kiểm chứng |
|---|---|---|
| Tần số đóng cắt $f_s$ | $100\text{ kHz}$ | Khớp `Control_PFC.pdf` (slide 17), cân bằng kích thước $L$ & thời gian xử lý MCU/DSP |
| Cuộn cảm $L$ & nội trở $r_L$ | $L = 1.0\text{ mH}$ *(tạm chốt; có thể thử giá trị khác ở Bước 4)*; $r_L$: `[Chưa chốt]` | $\Delta i_{L,pp,\max} = 1.00\text{ A}$ ($14.0\%\text{–}17.1\% < 20\%$ trên dải $220\text{ V}\pm 10\%$); TI `SLUSBQ5D`/`TIDUCO0A`; `261212_MachLuc_LC_v1.m` |
| Tụ đầu ra $C$ & $r_{\text{esr}}$ | $C = 820\,\mu\text{F}$ *(tạm chốt; có thể thử giá trị khác ở Bước 4)*; $r_{\text{esr}}$: `[Chưa chốt]` | $\Delta V_{o,pp} = 9.70\text{ V}$ ($50\text{ Hz}$) / $9.80\text{ V}$ ($49.5\text{ Hz}$) $\le 10\text{ V}$, đạt hold-up ($571.4\,\mu\text{F}$); `Control_PFC.pdf` slide 3 & TI `SLUSBQ5D` |
| Đối tượng vòng dòng $G_{id}(s)$ (hạ bậc) | $\frac{U_o}{sL} = \frac{400}{10^{-3}s}$ ($f_{0\text{dB}} = 63.66\text{ kHz}$) | Hạ bậc tần số cao ($|Z_C| \ll R$, $f \gg 150\text{ Hz}$), pha $-90^\circ$; `MoHinhHoa_BoostPFC_v1.m` (`fig3_bode_Gid.png`) |
| Đối tượng vòng áp $G_{vi}(s)$ (hạ bậc) | $\frac{44}{1 + s/15.24}$ V/A ($f_p = 2.43\text{ Hz}$) | Hạ bậc tần số thấp ($|Z_L| \ll R$, $f \ll f_{\text{RHZ}} = 7.7\text{ kHz}$), $U_s = 220\text{ V}_{\text{rms}}$; `MoHinhHoa_BoostPFC_v1.m` (`fig4_bode_Gvi.png`) |
| Vòng dòng: $f_{ci}$, $PM_i$, $G_{ci}(s)$ | $f_{ci} = 10\text{ kHz}$ ($f_s/10$), $PM_i = 60^\circ$, $GM_i = \infty\;(f>0)$, $f_{zi} = 2.68\text{ kHz}$, $f_{pi} = 37.32\text{ kHz}$, $K_{ci} = 2644.55$, $\|G_{ci}(100\text{ kHz})\| = 0.0549$ ($-25.2\text{ dB}$) | Đồng bộ ECEN 5807 Design #2 cho Bước 3–4–5 (`ThietKe_BoBuLoai2_v1.m`, `fig5`, `ThamSo_PFC_BU2.m`) |
| Vòng áp: $f_{cv}$, $PM_v$, $G_{cv}(s)$ | $f_{cv} = 15\text{ Hz}$, $PM_v = 45^\circ$, $GM_v = \infty$, $f_{zv} = 7.67\text{ Hz}$, $f_{pv} = 29.32\text{ Hz}$, $K_{cv} = 6.863$, $\|G_{cv}(100\text{ Hz})\| = 0.040$ ($-27.9\text{ dB}$) | `Control_PFC.pdf` slide 10–16; `ThietKe_BoBuLoai2_v1.m` (`fig6`) |
| Khối PLL (cấu trúc & tham số) | **SOGI-PLL 1 pha chuẩn hóa:** $k_{\text{SOGI}} = 1.0$, $\omega_0 = 2\pi\cdot 50\text{ rad/s}$, PI vòng khóa pha $f_n = 10\text{ Hz}, \zeta = 0.707$ ($K_{p,\text{pll}} = 88.844, K_{i,\text{pll}} = 3947.84$), $T_s = 10\,\mu\text{s}$ *(chờ Minh chạy kiểm chứng R2025b)* | Đã kiểm chứng lý thuyết trên lưới méo hài 8% (H3+H5) & $\pm 10\%$ áp / $49.5\text{–}50.5\text{ Hz}$ (sai số pha $< 0.43^\circ$); mã nguồn trong `Ban_giao_..._STM32F103.pdf` |
| Dòng MCU & dải đo ($H_i, H_v, K_d$) | **`STM32F103C8T6`** (ARM Cortex-M3 `72 MHz`, không FPU $\to$ `Q15/int32`, ADC 12-bit $0\text{–}3.3\text{ V}$, `TIM1` `72 MHz`); $U_{o,\max} = 500\text{ V}$ ($H_v = 8.19\;\text{count/V}$, $V_{o,\text{ref,cnt}} = 3276$), $I_{L,\max} = 20\text{ A}$ ($H_i = 204.75\;\text{count/A}$, $I_{v,\max} = 16\text{ A} \leftrightarrow 3276\;\text{count}$), $U_{s,\max} = \pm 400\text{ V}$ (offset $+1.65\text{ V} / 2048$, $H_{us} = 5.11875$); DPWM `TIM1` Up-Down `ARR = 360`, $K_d = 1/360$, `CCR` $\in [4, 342]$, $t_{d1} = 2.5\,\mu\text{s}$ | Đồng bộ nhóm theo MCU của slide mẫu Nhóm 8; `ThamSo_va_KiemChung_STM32F103_R2025b.m`, `5807_Digital_Model1.pdf` Design #2 |
| Chu kỳ trích mẫu ($T_{s,i}, T_{s,v}$) & $G_c(z)$ | $T_{s,i} = 10\,\mu\text{s}$ ($100\text{ kHz}$), $T_{s,v} = 200\,\mu\text{s}$ ($5\text{ kHz} = 20\,T_{s,i}$); Tustin `Gci_z` (`a1=0.920616, a2=0.079384, b0=0.161601, b1=0.0250944, b2=-0.136507`; `PM_z = 32.68°, GM_z = 6.46 dB` với `ZOH + 2.5 us`) & `Gcv_z` (`a1=1.963821, a2=-0.963821, b0=0.0646816, b1=0.000620746, b2=-0.0640608`; `PM_z = 44.43°/43.34°`) | `ThamSo_va_KiemChung_STM32F103_R2025b.m` & `Ban_giao_..._STM32F103.pdf` (đang chờ Minh nâng cấp `MP_PFC_BOOST_DIGITAL.slx` trên R2025b và xuất kết quả KB1–KB4) |

---

## 6. Lộ trình 6 bước làm lại BTL Đề 35

- [x] **Bước 1:** Chốt yêu cầu kỹ thuật ($PF \ge 0.99$, $THD_i < 5\%$ theo `Grid requirements.pptx` EN 50160 / IEEE 1547 / IEC 61000-3-2 Class A) & tạm chốt $f_s = 100\text{ kHz}, L = 1.0\text{ mH}, C = 820\,\mu\text{F}$ *(đồ thị minh họa $L, C$ chưa phê duyệt — sẽ lấy dạng sóng mô phỏng zoom cận cảnh & thử thêm các giá trị $L, C$ khác ở Bước 4 & Bước 6)*.
- [x] **Bước 2:** Mô hình hóa Boost PFC chế độ dòng trung bình (ACM) — xây dựng & hạ bậc hàm truyền vòng dòng $G_{id}(s) \approx \frac{U_o}{sL}$ ($f_{0\text{dB}} = 63.66\text{ kHz}$) và vòng áp $G_{vi}(s) \approx \frac{U_s}{U_o}\frac{R}{2}\frac{1}{1+s/\omega_p}$ ($G_{vi}(0) = 44\text{ V/A}, f_p = 2.43\text{ Hz}$); đã kiểm chứng & xuất 2 đồ thị Bode trục Hz (`MoHinhHoa_BoostPFC_v1.m`, `fig3_bode_Gid.png`, `fig4_bode_Gvi.png`).
- [x] **Bước 3:** Tổng hợp bộ bù loại 2 cho vòng dòng → vòng áp ($f_{ci}=10\text{ kHz}, PM_i=60^\circ$ đồng bộ ECEN 5807 Design #2; $f_{cv}=15\text{ Hz}, PM_v=45^\circ$; Bode trục Hz so sánh không bù vs. có bù tại `ThietKe_BoBuLoai2_v1.m`, `fig5_bode_vongdong_Type2.png`, `fig6_bode_vongap_Type2.png`; phần minh họa PM ↔ đáp ứng quá độ cho slide sẽ cân nhắc bổ sung ở Bước 6 nếu cần).
- [ ] **Bước 4:** Tự dựng & chạy mô phỏng nguyên lý Simulink (tham khảo cấu trúc `PFC_TKDTCS.slx`), kiểm tra đổi tải, lưới $\pm 10\% / \pm 1\%$ & lưới méo sóng hài + **PLL**, phân tích định lượng `PF`, `THDi`, $\Delta V_o$.
- [x] **Bước 5:** Chốt chuyển toàn nhóm sang MCU `STM32F103C8T6` ($72\text{ MHz}$ Cortex-M3 không FPU $\to$ `Q15/int32`, $H_v = 8.19, H_i = 204.75, H_{us} = 5.11875$, `TIM1` Up-Down `ARR = 360`, $K_d = 1/360$, $T_{s,i} = 10\,\mu\text{s}, T_{s,v} = 200\,\mu\text{s}$, $t_{d1} = 2.5\,\mu\text{s}$, $I_{v,\max} = 16\text{ A} / 3276\;\text{count}$, Tustin $G_c(z)$ với `PM_z = 32.68°, GM_z = 6.46 dB`). Đã xuất gói bàn giao PDF + script R2025b tại `MP_PFC_DTCS/` cho Minh chạy đồng bộ các kịch bản KB1–KB4 trên Simscape Electrical. *(Trước đó đã kiểm chứng thành công mô hình nguyên mẫu `PFC_BU2_Digital.slx` trên `F28379D` tại `fig8_sosanh_nguyenly_vs_so.png`: `400.01 V, PF = 0.9982, THDi = 1.98%`.)*
- [ ] **Bước 6:** Hoàn thiện Slide HUST RED 16:9 (đánh số trang, mạch lạc, chuẩn bị hỏi đáp 30 phút).

---

## 7. Phân công 2 thành viên

- **Nghiêm Trọng Đông (`20232001`):** Hoàn thiện tính toán lý thuyết Bước 1–3 & Bước 5 (`STM32F103C8T6` + `SOGI-PLL`), lập tài liệu bàn giao + script R2025b (`MP_PFC_DTCS/`), và tổng hợp slide HUST RED 16:9 (Bước 6).
- **Nguyễn Quang Minh (`20232193`):** Nâng cấp `MP_PFC_BOOST.slx` và `MP_PFC_BOOST_DIGITAL.slx` trên MATLAB R2025b (`Simscape Electrical`) theo tài liệu bàn giao, chạy đầy đủ kịch bản KB1–KB4 và xuất ảnh 300 dpi + bảng số liệu `phan_tich_pfc` gửi lại ghép slide.
