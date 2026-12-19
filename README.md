# RV32I RISC-V İşlemci Tasarımı (Verilog)

Bu depo, Verilog HDL ile geliştirilen **RV32I** tabanlı RISC-V işlemci modüllerini içerir. Depoda şu anda çalışır durumda bir **Tek Döngülü (Single-Cycle)** çekirdek ile buna ait testbench yer almaktadır. **5 Aşamalı Pipeline** mimarisi ise henüz eksiktir ve geliştirme süreci devam etmektedir.

## Modüller

### 1. Ortak Modüller (`rtl/common/`)
* **`rv32i_decoder`** ([rv32i_decoder.v](rtl/common/rv32i_decoder.v)) — 32-bit komutu alanlarına (`opcode`, `rd`, `rs1`, `rs2`, `funct3`, `funct7`) ayırır; I, S ve B tipi işaret genişletmeli sabitleri (`imm_i`, `imm_s`, `imm_b`) üretir.
* **`rv32i_control`** ([rv32i_control.v](rtl/common/rv32i_control.v)) — `opcode` değerine göre `R_TYPE`, `I_TYPE`, `LOAD`, `STORE` ve `BRANCH` komut grupları için veri yolu kontrol sinyallerini ve `alu_op` kodunu üretir.
* **`rv32i_alu_control`** ([rv32i_alu_control.v](rtl/common/rv32i_alu_control.v)) — `alu_op`, `funct3` ve `funct7[5]` sinyallerini kullanarak ALU işlem kodunu (`alu_ctrl`) belirler.
* **`rv32i_alu`** ([rv32i_alu.v](rtl/common/rv32i_alu.v)) — `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR` ve `AND` işlemlerini gerçekleştirir; sonuç sıfır olduğunda `zero` bayrağını üretir.
* **`rv32i_regfile`** ([rv32i_regfile.v](rtl/common/rv32i_regfile.v)) — `x0` yazmacı sabit `0` olarak korunan 32x32-bit yazmaç öbeğidir (kombinasyonel okuma, saat kenarında senkron yazma).

### 2. Tek Döngülü Çekirdek (`rtl/single_cycle/`)
* **`rv32i_single_cycle`** ([rv32i_single_cycle.v](rtl/single_cycle/rv32i_single_cycle.v)) — Ortak alt modülleri ve senkron sıfırlamalı (`rst`) Program Sayacı (PC) mantığını birleştiren üst modüldür. `pc + 4` ve koşullu dallanma (`branch && alu_zero`) mantığıyla temel aritmetik, mantıksal, bellek erişimi (`lw`/`sw`) ve dallanma (`beq`) komutlarını yürütür.

### 3. Pipeline Bileşenleri (`rtl/pipeline/`) — *Eksik / Geliştirme Devam Ediyor*
Pipeline mimarisi henüz tamamlanmamıştır; aşama yazmaçları, yönlendirme ve tehlike algılama birimleri yazılmış olup üst modül ile testbench geliştirme süreci devam etmektedir:

* **`if_id_reg`** ([if_id_reg.v](rtl/pipeline/if_id_reg.v)) — IF ve ID aşamaları arasında yer alan, `rst`, `stall` ve `flush` destekli pipeline yazmacıdır.
* **`id_ex_reg`** ([id_ex_reg.v](rtl/pipeline/id_ex_reg.v)) — ID ve EX aşamaları arasında veri, yazmaç adresleri ve kontrol sinyallerini aktaran, `rst` ve `flush` destekli pipeline yazmacıdır.
* **`ex_mem_reg`** ([ex_mem_reg.v](rtl/pipeline/ex_mem_reg.v)) — EX ve MEM aşamaları arasında ALU sonucu, bellek yazma verisi, hedef yazmaç ve kontrol sinyallerini aktaran `rst` destekli pipeline yazmacıdır.
* **`mem_wb_reg`** ([mem_wb_reg.v](rtl/pipeline/mem_wb_reg.v)) — MEM ve WB aşamaları arasında ALU sonucu, bellekten okunan veri, hedef yazmaç ve kontrol sinyallerini aktaran `rst` destekli pipeline yazmacıdır.
* **`rv32i_forwarding_unit`** ([rv32i_forwarding_unit.v](rtl/pipeline/rv32i_forwarding_unit.v)) — Veri tehlikelerini çözmek için `MEM` ve `WB` aşamalarından ALU girişlerine yönlendirme (`FWD_NONE`, `FWD_WB`, `FWD_MEM`) sinyallerini üretir (`x0` hariç, `MEM` önceliklidir).
* **`rv32i_hazard_unit`** ([rv32i_hazard_unit.v](rtl/pipeline/rv32i_hazard_unit.v)) — Load-use veri tehlikelerini algılayarak `pc_stall`, `if_id_stall` ve `id_ex_flush` sinyallerini üretir (`x0` hariç).
* Pipeline üst modülü ve pipeline testbench dosyaları henüz eklenmemiştir.

## Testbench (`tb/`)
* **`tb_rv32i_single_cycle`** ([tb_rv32i_single_cycle.v](tb/tb_rv32i_single_cycle.v)) — `rv32i_single_cycle` çekirdeğini 32 kelimelik komut (`imem`) ve veri (`dmem`) bellek modelleriyle simüle eder.

**Test Edilen Komut Akışı:**
1. `addi x1, x0, 5` (`x1 = 5`)
2. `addi x2, x0, 10` (`x2 = 10`)
3. `add x3, x1, x2` (`x3 = 15`)
4. `sw x3, 0(x0)` (`dmem[0] = 15`)
5. `lw x4, 0(x0)` (`x4 = 15`)
6. `beq x3, x4, 8` (`x3 == x4` olduğundan `imem[7]` adresine dallanır)
7. `addi x5, x0, 1` *(dallanma nedeniyle atlanır)*
8. `addi x5, x0, 7` (`x5 = 7`)

## Klasör Yapısı

```text
.
├── LICENSE
├── README.md
├── rtl/
│   ├── common/
│   │   ├── rv32i_alu.v
│   │   ├── rv32i_alu_control.v
│   │   ├── rv32i_control.v
│   │   ├── rv32i_decoder.v
│   │   └── rv32i_regfile.v
│   ├── pipeline/
│   │   ├── ex_mem_reg.v
│   │   ├── id_ex_reg.v
│   │   ├── if_id_reg.v
│   │   ├── mem_wb_reg.v
│   │   ├── rv32i_forwarding_unit.v
│   │   └── rv32i_hazard_unit.v
│   └── single_cycle/
│       └── rv32i_single_cycle.v
└── tb/
    └── tb_rv32i_single_cycle.v
```
