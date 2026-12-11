
`timescale 1ns/1ps

module tb_seeprom;

    reg i_clk;
    reg i_i2c_scl;
    reg i_i2c_sda;

    wire o_i2c_sda;

    reg [7:0] control_byte;

    // Instancia a SecureEEPROM
    seeprom dut (
        .i_clk(i_clk),
        .i_i2c_scl(i_i2c_scl),
        .i_i2c_sda(i_i2c_sda),
        .o_i2c_sda(o_i2c_sda)
    );

    // Clock interno: periodo de 10 ns
    initial begin
        i_clk = 0;
        forever #5 i_clk = ~i_clk;
    end

    // Aguarda dois ciclos do clock interno
    task wait_internal;
        begin
            repeat (2) @(posedge i_clk);
            #1;
        end
    endtask

    // Transmite um bit pelo barramento I2C
    task send_bit;
	input bit_value;
	begin
	    // SCL baixo: prepara o dado
	    i_i2c_scl = 0;
	    i_i2c_sda = bit_value;
	    repeat (3) @(posedge i_clk);
	    #1;

	    // SCL alto: circuito amostra o dado
	    i_i2c_scl = 1;
	    repeat (3) @(posedge i_clk);
	    #1;
	end
    endtask
    // Transmite um byte, do bit mais significativo
    // para o menos significativo.
    task send_byte;
        input [7:0] value;
        integer k;
        begin
            for (k = 7; k >= 0; k = k - 1) begin
                send_bit(value[k]);
            end
        end
    endtask

    // Pulso adicional para processamento do byte
    task process_byte;
        begin
            i_i2c_scl = 0;
            wait_internal();

            i_i2c_scl = 1;
            wait_internal();
        end
    endtask

    // Ciclo de ACK
    task ack_cycle;
        begin
            i_i2c_scl = 0;
            wait_internal();

            i_i2c_scl = 1;
            wait_internal();
        end
    endtask

    // Sequencia principal
    initial begin

        $dumpfile("seeprom.vcd");
        $dumpvars(0, tb_seeprom);

        control_byte = 8'hA0;

        // Estado inicial do barramento
        i_i2c_scl = 1;
        i_i2c_sda = 1;

        wait_internal();

        $display("--------------------------------");
        $display("INICIO DA SIMULACAO I2C");
        $display("--------------------------------");

        // START: SDA cai enquanto SCL esta alto
        i_i2c_sda = 0;
        wait_internal();

        // SCL cai: FSM entra em LOAD_CONTROL
        i_i2c_scl = 0;
        wait_internal();

        $display("START detectado.");
        $display("Transmitindo byte: 0x%h", control_byte);

        // Transmite os oito bits
        send_byte(control_byte);

        // A implementacao verifica o contador em
        // um evento de subida subsequente.
        process_byte();

        // Permite a resposta ACK e a transicao
        // para LOAD_ADDRESS.
        // ack_cycle();

        // Segundo byte: endereco da EEPROM
        $display("Transmitindo endereco: 0x20");

        send_byte(8'h20);

        // Recebe ACK e avanca para I2C_WRITE
        ack_cycle();

        $display("Transmitindo dado: 0x5A");
        send_byte(8'h5A);
        process_byte();
        ack_cycle();

        $display("--------------------------------");
        $display("RESULTADO DA TRANSMISSAO");
        $display("i2c_control = 0x%h", dut.i2c_control);
        $display("i2c_address = 0x%h", dut.i2c_address);
        $display("i2c_address_valid = %b", dut.i2c_address_valid);
        $display("i2c_state = %0d", dut.i2c_state);
        $display("mem_secure = %b", dut.mem_secure);
        $display("--------------------------------");


        #10;

        $display("--------------------------------");
        $display("RESULTADO DA ESCRITA");
        $display("Endereco 0x20 = %h", dut.mem_storage[8'h20]);
        $display("Estado FSM = %0d", dut.i2c_state);
        $display("--------------------------------");
  

        #20;
        $finish;
    end

    // Monitoramento dos sinais
    initial begin
	$monitor(
    		"t=%0t clk=%b SCL=%b SDA=%b OUT=%b STATE=%0d CONTROL=%h BITS=%0d ADDR=%h ADDR_BITS=%0d",
    		    $time,
    		    i_clk,
		    i_i2c_scl,
		    i_i2c_sda,
		    o_i2c_sda,
		    dut.i2c_state,
		    dut.i2c_control,
		    dut.i2c_control_bits,
		    dut.i2c_address,
		    dut.i2c_address_bits
		);
    end

endmodule

