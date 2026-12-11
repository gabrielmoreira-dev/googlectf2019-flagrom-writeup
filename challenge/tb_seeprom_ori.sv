
`timescale 1ns/1ps

module tb_seeprom;

    reg i_clk;
    reg i_i2c_scl;
    reg i_i2c_sda;

    wire o_i2c_sda;

    // Instancia a SecureEEPROM
    seeprom dut (
        .i_clk(i_clk),
        .i_i2c_scl(i_i2c_scl),
        .i_i2c_sda(i_i2c_sda),
        .o_i2c_sda(o_i2c_sda)
    );

    // Clock de 10 ns
    initial begin
        i_clk = 0;
        forever #5 i_clk = ~i_clk;
    end

    // Estimulos
    initial begin

        $dumpfile("seeprom.vcd");
        $dumpvars(0, tb_seeprom);

        // Inicializa o barramento
        i_i2c_scl = 1;
        i_i2c_sda = 1;

        // Aguarda inicializacao dos sinais internos
        #30;

        // START: SDA passa de 1 para 0 com SCL alto
        i_i2c_sda = 0;

        #20;

        // SCL passa para nivel baixo
        i_i2c_scl = 0;

        #30;

        // Finaliza o teste
        $finish;
    end

    // Monitoramento
    initial begin
        $monitor(
            "tempo=%0t clk=%b SCL=%b SDA=%b saida=%b",
            $time,
            i_clk,
            i_i2c_scl,
            i_i2c_sda,
            o_i2c_sda
        );
    end

endmodule

