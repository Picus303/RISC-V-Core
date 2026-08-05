package csr_pkg;
    /*
     * Une adresse de CSR fait toujours 12 bits, independamment de XLEN.
     * Ces valeurs viennent de l'architecture privilegiee RISC-V : ce ne sont
     * pas des choix configurables du cœur.
     */
    parameter int unsigned CSR_ADDRESS_BITS = 12;

    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MSTATUS  = 12'h300;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MISA     = 12'h301;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MIE      = 12'h304;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MTVEC    = 12'h305;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MSCRATCH = 12'h340;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MEPC     = 12'h341;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MCAUSE   = 12'h342;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MTVAL    = 12'h343;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MIP      = 12'h344;

    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MVENDORID = 12'hF11;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MARCHID   = 12'hF12;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MIMPID    = 12'hF13;
    parameter logic [CSR_ADDRESS_BITS-1:0] CSR_MHARTID   = 12'hF14;

    // Champs de mstatus utiles a une machine qui ne propose que le mode M.
    parameter int unsigned MSTATUS_MIE_BIT  = 3;
    parameter int unsigned MSTATUS_MPIE_BIT = 7;
    parameter int unsigned MSTATUS_MPP_LSB  = 11;
    parameter int unsigned MSTATUS_MPP_MSB  = 12;
    parameter logic [1:0] PRIVILEGE_MACHINE = 2'b11;

    parameter int unsigned MIE_MSIE_BIT = 3;
    parameter int unsigned MIE_MTIE_BIT = 7;
    parameter int unsigned MIE_MEIE_BIT = 11;
    parameter int unsigned MIP_MSIP_BIT = 3;
    parameter int unsigned MIP_MTIP_BIT = 7;
    parameter int unsigned MIP_MEIP_BIT = 11;

    // Codes mcause des exceptions synchrones actuellement prises en charge.
    parameter int unsigned EXCEPTION_INSTRUCTION_ADDRESS_MISALIGNED = 0;
    parameter int unsigned EXCEPTION_INSTRUCTION_ACCESS_FAULT = 1;
    parameter int unsigned EXCEPTION_ILLEGAL_INSTRUCTION = 2;
    parameter int unsigned EXCEPTION_BREAKPOINT = 3;
    parameter int unsigned EXCEPTION_LOAD_ADDRESS_MISALIGNED = 4;
    parameter int unsigned EXCEPTION_LOAD_ACCESS_FAULT = 5;
    parameter int unsigned EXCEPTION_STORE_ADDRESS_MISALIGNED = 6;
    parameter int unsigned EXCEPTION_STORE_ACCESS_FAULT = 7;
    parameter int unsigned EXCEPTION_ECALL_FROM_MACHINE = 11;

    parameter int unsigned INTERRUPT_MACHINE_SOFTWARE = 3;
    parameter int unsigned INTERRUPT_MACHINE_TIMER = 7;
    parameter int unsigned INTERRUPT_MACHINE_EXTERNAL = 11;
endpackage
