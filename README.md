# RV32I RISC-V İşlemci Tasarımı (Verilog)

Bu depo, Verilog HDL ile geliştirilen **RV32I** tabanlı RISC-V işlemci modüllerini içerir. Depoda **Tek Döngülü (Single-Cycle)** çekirdek (`rv32i_single_cycle`), **5 Aşamalı Pipeline** çekirdek (`rv32i_pipeline`) ve her iki çekirdek için testbench dosyaları yer almaktadır.

## Modüller

### 1. Ortak Modüller (`rtl/common/`)
* **`rv32i_decoder`** ([rv32i_decoder.v](rtl/common/rv32i_decoder.v)) — 32-bit komutu alanlarına (`opcode`, `rd`, `rs1`, `rs2`, `funct3`, `funct7`) ayırır; I, S ve B tipi işaret genişletmeli sabitleri (`imm_i`, `imm_s`, `imm_b`) üretir.
* **`rv32i_control`** ([rv32i_control.v](rtl/common/rv32i_control.v)) — `opcode` değerine göre `R_TYPE`, `I_TYPE`, `LOAD`, `STORE` ve `BRANCH` komut grupları için veri yolu kontrol sinyallerini ve `alu_op` kodunu üretir.
* **`rv32i_alu_control`** ([rv32i_alu_control.v](rtl/common/rv32i_alu_control.v)) — `alu_op`, `funct3` ve `funct7[5]` sinyallerini kullanarak ALU işlem kodunu (`alu_ctrl`) belirler.
* **`rv32i_alu`** ([rv32i_alu.v](rtl/common/rv32i_alu.v)) — `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR` ve `AND` işlemlerini gerçekleştirir; sonuç sıfır olduğunda `zero` bayrağını üretir.
* **`rv32i_regfile`** ([rv32i_regfile.v](rtl/common/rv32i_regfile.v)) — `x0` yazmacı sabit `0` olarak korunan 32x32-bit yazmaç öbeğidir (kombinasyonel okuma, saat kenarında senkron yazma).

### 2. Tek Döngülü Çekirdek (`rtl/single_cycle/`)
* **`rv32i_single_cycle`** ([rv32i_single_cycle.v](rtl/single_cycle/rv32i_single_cycle.v)) — Ortak alt modülleri ve senkron sıfırlamalı (`rst`) Program Sayacı (PC) mantığını birleştiren üst modüldür. `pc + 4` ve koşullu dallanma (`branch && alu_zero`) mantığıyla temel aritmetik, mantıksal, bellek erişimi (`lw`/`sw`) ve dallanma (`beq`) komutlarını yürütür.

### 3. 5 Aşamalı Pipeline Çekirdek ve Bileşenleri (`rtl/pipeline/`)
* **`rv32i_pipeline`** ([rv32i_pipeline.v](rtl/pipeline/rv32i_pipeline.v)) — Ortak alt modülleri, 4 aşama yazmacını (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`), yönlendirme (`rv32i_forwarding_unit`) ve tehlike algılama (`rv32i_hazard_unit`) birimlerini birleştiren 5 aşamalı (`IF`, `ID`, `EX`, `MEM`, `WB`) pipeline üst modülüdür. Veri yönlendirme, load-use duraklatma/boşaltma (`stall`/`flush`) ve dallanma (`branch_taken`) boşaltma mantığını yürütür.
* **`if_id_reg`** ([if_id_reg.v](rtl/pipeline/if_id_reg.v)) — IF ve ID aşamaları arasında yer alan, `rst`, `stall` ve `flush` destekli pipeline yazmacıdır.
* **`id_ex_reg`** ([id_ex_reg.v](rtl/pipeline/id_ex_reg.v)) — ID ve EX aşamaları arasında veri, yazmaç adresleri ve kontrol sinyallerini aktaran, `rst` ve `flush` destekli pipeline yazmacıdır.
* **`ex_mem_reg`** ([ex_mem_reg.v](rtl/pipeline/ex_mem_reg.v)) — EX ve MEM aşamaları arasında ALU sonucu, bellek yazma verisi, hedef yazmaç ve kontrol sinyallerini aktaran `rst` destekli pipeline yazmacıdır.
* **`mem_wb_reg`** ([mem_wb_reg.v](rtl/pipeline/mem_wb_reg.v)) — MEM ve WB aşamaları arasında ALU sonucu, bellekten okunan veri, hedef yazmaç ve kontrol sinyallerini aktaran `rst` destekli pipeline yazmacıdır.
* **`rv32i_forwarding_unit`** ([rv32i_forwarding_unit.v](rtl/pipeline/rv32i_forwarding_unit.v)) — Veri tehlikelerini çözmek için `MEM` ve `WB` aşamalarından ALU girişlerine yönlendirme (`FWD_NONE`, `FWD_WB`, `FWD_MEM`) sinyallerini üretir (`x0` hariç, `MEM` önceliklidir).
* **`rv32i_hazard_unit`** ([rv32i_hazard_unit.v](rtl/pipeline/rv32i_hazard_unit.v)) — Load-use veri tehlikelerini algılayarak `pc_stall`, `if_id_stall` ve `id_ex_flush` sinyallerini üretir (`x0` hariç).

## Testbench (`tb/`)

### 1. `tb_rv32i_single_cycle` ([tb_rv32i_single_cycle.v](tb/tb_rv32i_single_cycle.v))
`rv32i_single_cycle` çekirdeğini 32 kelimelik komut (`imem`) ve veri (`dmem`) bellek modelleriyle simüle eder.

**Test Edilen Komut Akışı:**
1. `addi x1, x0, 5` (`x1 = 5`)
2. `addi x2, x0, 10` (`x2 = 10`)
3. `add x3, x1, x2` (`x3 = 15`)
4. `sw x3, 0(x0)` (`dmem[0] = 15`)
5. `lw x4, 0(x0)` (`x4 = 15`)
6. `beq x3, x4, 8` (`x3 == x4` olduğundan `imem[7]` adresine dallanır)
7. `addi x5, x0, 1` *(dallanma nedeniyle atlanır)*
8. `addi x5, x0, 7` (`x5 = 7`)

### 2. `tb_rv32i_pipeline` ([tb_rv32i_pipeline.v](tb/tb_rv32i_pipeline.v))
`rv32i_pipeline` çekirdeğini 32 kelimelik komut (`imem`, `NOP` ile başlatılmış) ve veri (`dmem`, `0` ile başlatılmış) bellek modelleriyle simüle eder; `$monitor` ile aşama sinyallerini izler ve simülasyon sonunda `dmem[0]` ile `dmem[1]` değerlerini yazdırır.

**Test Edilen Komut Akışı:**
1. `addi x1, x0, 5` (`x1 = 5`)
2. `addi x2, x0, 10` (`x2 = 10`)
3. `add x3, x1, x2` *(Forwarding testi, `x3 = 15`)*
4. `sw x3, 0(x0)` *(Forwarding ile belleğe yazma, `dmem[0] = 15`)*
5. `lw x4, 0(x0)` (`x4 = 15`)
6. `addi x5, x4, 1` *(Load-use stall + forwarding, `x5 = 16`)*
7. `beq x5, x5, 8` *(Branch flush ile `imem[8]` adresine dallanır)*
8. `addi x6, x0, 99` *(flush ile iptal edilir)*
9. `addi x6, x0, 1` (`x6 = 1`)
10. `sw x6, 4(x0)` (`dmem[1] = 1`)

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
│   │   ├── rv32i_hazard_unit.v
│   │   └── rv32i_pipeline.v
│   └── single_cycle/
│       └── rv32i_single_cycle.v
└── tb/
    ├── tb_rv32i_pipeline.v
    └── tb_rv32i_single_cycle.v
```
