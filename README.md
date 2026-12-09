# Google CTF 2019 - Flagrom (Hardware)

Write-up e reprodução do desafio **Flagrom**, categoria Hardware do Google CTF 2019, desenvolvido como avaliação (E5) da disciplina **Segurança Cibernética (CCO-04.2.01)**, PPGCC, UFSCar.

## Membros do grupo
- Bruno Camargo Ribeiro
- Bruno Hiroki Nagao Anhaia
- Cilene Renata Real
- Emerson Hermann Lira dos Santos
- Gabriel Alves Moreira
- Jonathan Choy Rivera
- Stephanie Maria Braga
- Thayná Marostica Machado da Silva
---

## Introdução

O avanço da tecnologia e a crescente utilização de dispositivos eletrônicos conectados tornam a segurança de hardware um aspecto fundamental da segurança da informação. Microcontroladores, memórias e interfaces de comunicação são componentes presentes em diversos sistemas computacionais e podem armazenar informações confidenciais que precisam ser protegidas contra acessos não autorizados.

Nesse contexto, o desafio Google CTF 2019 – Flagrom, da categoria Hardware, apresenta uma situação prática de exploração de vulnerabilidade em um dispositivo de memória **EEPROM** protegido. O cenário utiliza um microcontrolador Intel 8051 conectado a uma memória denominada **SecureEEPROM**, responsável por armazenar uma informação secreta (flag).

O desafio consiste em analisar o funcionamento do firmware e a implementação do dispositivo de memória, identificando possíveis falhas no mecanismo de proteção. A partir dessa análise, o participante deve desenvolver uma estratégia capaz de contornar as restrições de acesso e recuperar a informação armazenada.

A atividade permite compreender como falhas na implementação de mecanismos de segurança em hardware podem comprometer a confidencialidade dos dados, mesmo quando existem controles específicos para impedir acessos não autorizados.

---

## 1. Identificação do desafio e objetivo

- **Nome:** Google CTF 2019 – Flagrom.
- **Competição:** Google Capture The Flag (CTF) 2019 – Qualificatórias.
- **Categoria:** Hardware.
- **Área de conhecimento:** Segurança da informação, segurança de hardware, engenharia reversa e arquitetura de computadores.

**Tecnologias envolvidas:**
- Microcontrolador Intel 8051.
- Memória SecureEEPROM.
- Protocolo de comunicação I²C.
- Linguagem de programação C.
- Linguagem de descrição de hardware SystemVerilog.
- Simulação de hardware e análise de firmware.

**Objetivo do desafio:**

Identificar e explorar uma vulnerabilidade no mecanismo de proteção da memória SecureEEPROM para contornar o bloqueio aplicado à região que contém a flag e recuperar seu conteúdo.

Para isso, o participante recebe arquivos que permitem analisar o funcionamento do sistema, incluindo o código-fonte do firmware, sua versão compilada, o código de descrição da memória em SystemVerilog e um executável responsável pela simulação do ambiente.

O principal objetivo técnico é demonstrar que a implementação do mecanismo de controle de acesso apresenta uma falha lógica que pode ser explorada por meio da manipulação direta da comunicação I²C.

---

## 2. Conceitos Teóricos:

Para compreender e resolver o desafio Flagrom, é necessário conhecer alguns conceitos relacionados à arquitetura de computadores, memória, comunicação entre dispositivos e segurança de hardware.

**2.1. Microcontrolador Intel 8051:**

O Intel 8051 é uma arquitetura clássica de microcontrolador utilizada em sistemas embarcados. Um microcontrolador integra componentes necessários à execução de programas, como unidade de processamento, memória e interfaces de entrada e saída.

No desafio, ele executa o firmware e o código fornecido pelo participante, além de intermediar a comunicação com a memória **SecureEEPROM**.

**2.2. Memória EEPROM:**

**EEPROM** (**Electrically Erasable Programmable Read-Only Memory**) é um tipo de memória não volátil que permite armazenar informações mesmo quando o equipamento está desligado.

No desafio, a memória possui capacidade de 256 bytes, organizados em quatro bancos de 64 bytes cada. A flag é armazenada no banco 1 (o segundo banco), a partir do endereço 64.

O firmware aplica um mecanismo de proteção a esse banco, impedindo que seu conteúdo seja acessado pelas operações convencionais de leitura.

**2.3. SecureEEPROM e controle de acesso:**

A **SecureEEPROM** é uma memória simulada que implementa mecanismos de proteção para restringir o acesso a determinadas regiões de armazenamento.

Nesse desafio, a proteção é realizada por meio de indicadores (bits) associados aos bancos de memória. Quando um banco é protegido, o dispositivo deve impedir operações de leitura e escrita não autorizadas.

O aspecto relevante é que a implementação dessa proteção apresenta uma inconsistência na verificação dos endereços durante operações consecutivas de leitura e escrita. Essa falha permite explorar uma situação em que a memória aceita uma operação que deveria ser bloqueada.

**2.4. Protocolo I²C:**

O **I²C (Inter-Integrated Circuit)** é um protocolo de comunicação serial utilizado para conectar componentes eletrônicos, como microcontroladores, sensores e memórias.

A comunicação utiliza duas linhas principais:
- **SCL (Serial Clock)**: responsável pelo sinal de sincronização.
- **SDA (Serial Data)**: responsável pela transmissão e recepção dos dados.

No Flagrom, o protocolo I²C é utilizado para estabelecer a comunicação entre o microcontrolador 8051 e a memória SecureEEPROM.

O conhecimento desse protocolo é essencial porque a exploração depende da manipulação direta dos sinais de comunicação, permitindo executar operações que não são realizadas adequadamente pelo controlador convencional.

**2.5. GPIO e manipulação direta dos sinais:**

**GPIO (General Purpose Input/Output)** são portas de entrada e saída de uso geral que permitem controlar ou monitorar sinais elétricos.

No desafio, existem registradores que permitem manipular diretamente as linhas SCL e SDA. Isso possibilita implementar manualmente a comunicação I²C, técnica conhecida como bit-banging.

O **bit-banging** consiste em controlar os sinais de comunicação por meio de instruções de software, reproduzindo manualmente os níveis lógicos e as sequências necessárias para transmitir e receber dados.

Essa possibilidade é importante porque permite contornar algumas limitações do controlador I²C convencional e explorar o comportamento interno da memória.

**2.6. SystemVerilog e máquina de estados:**

**SystemVerilog** é uma linguagem utilizada para descrever, simular e verificar circuitos digitais.

No desafio, o arquivo `seeprom.sv` apresenta a implementação da **SecureEEPROM** por meio de uma máquina de estados finitos (Finite State Machine – FSM).

Essa máquina controla as etapas da comunicação, como:
- **I2C_IDLE**: estado de espera.
- **I2C_START**: identificação do início da comunicação.
- **I2C_LOAD_CONTROL**: recebimento do comando de controle.
- **I2C_LOAD_ADDRESS**: recebimento do endereço da memória.
- **I2C_READ**: operação de leitura.
- **I2C_WRITE**: operação de escrita.
A análise dessa implementação permite identificar como os comandos são processados e em quais condições o dispositivo permite ou bloqueia o acesso aos dados.

**2.7. Engenharia reversa e exploração de vulnerabilidades:**

Engenharia reversa é o processo de analisar um sistema, programa ou dispositivo para compreender seu funcionamento interno, especialmente quando não se dispõe de toda a documentação de projeto.

No Flagrom, essa análise envolve examinar o firmware em C, a descrição de hardware em SystemVerilog e o funcionamento do simulador.

A exploração da vulnerabilidade ocorre porque a verificação de segurança na leitura compara o estado do endereço atual com o do próximo (`i2c_address_secure` == `i2c_next_address_secure`), em vez de verificar adequadamente se o acesso à região atual está autorizado. Dessa forma, é possível contornar a restrição ao manipular a sequência e o estado interno.

**2.8. Conceito de vulnerabilidade lógica:**

Uma vulnerabilidade lógica ocorre quando um sistema implementa incorretamente suas regras de funcionamento ou validação, permitindo que determinadas operações sejam executadas de maneira diferente da prevista.

No desafio, a falha não está necessariamente na ausência de um mecanismo de proteção, mas na maneira como esse mecanismo foi implementado.

Isso demonstra que a existência de controles de segurança não garante, por si só, a proteção efetiva das informações armazenadas.

---

## 3. Tema e justificativa acadêmica

O desafio Google CTF 2019 – Flagrom foi escolhido por abordar um problema relevante na área de segurança da informação: a possibilidade de comprometer a confidencialidade de dados armazenados em dispositivos de hardware devido a falhas na implementação de mecanismos de proteção.

Sua relevância acadêmica está relacionada à integração de diferentes áreas da computação, especialmente arquitetura de computadores, sistemas embarcados, programação de baixo nível, protocolos de comunicação e segurança de hardware.

O desafio demonstra que mecanismos de controle de acesso podem apresentar vulnerabilidades mesmo quando foram projetados para impedir operações não autorizadas. Nesse caso, a falha está associada à lógica de validação dos endereços da memória SecureEEPROM, permitindo que operações de leitura ultrapassem as restrições inicialmente estabelecidas.

Além disso, a atividade proporciona uma aplicação prática de conceitos teóricos, pois exige que o participante compreenda o funcionamento do microcontrolador Intel 8051, analise o protocolo I²C e interprete uma implementação de hardware descrita em SystemVerilog.

Do ponto de vista acadêmico, o estudo contribui para o desenvolvimento de habilidades de análise crítica, investigação técnica, engenharia reversa e identificação de vulnerabilidades. Também permite compreender a importância da validação adequada de operações e da implementação correta de mecanismos de segurança em sistemas computacionais.

Portanto, o desafio é relevante para o estudo de segurança de hardware, pois evidencia como uma falha aparentemente específica na lógica de um dispositivo pode comprometer a proteção de informações confidenciais.

---

## 4. Ambiente de reprodução

O ambiente fornece **firmware.c**, um programa executado em um emulador Intel 8051, e **seeprom.sv**, um código-fonte **SystemVerilog** responsável por gerenciar a chamada **SecureEEPROM**. Após a execução do firmware, o emulador passa a executar o código de usuário fornecido pelo atacante.

Em condições normais, o firmware/código do usuário estabelece comunicação com a **EEPROM** por meio do protocolo **I2C**. 

Esse protocolo segue as etapas descritas abaixo (observe que os detalhes da implementação do emulador foram desconsiderados):
1. O código do usuário configura os dados necessários na região **XDATA**, no endereço **0xfe00**, com tamanho de **0x10 bytes**.
2. O código do usuário configura o sinalizador **I2C_STATE** como 1, localizado na região **SFR**, no endereço **0xfc**, com tamanho de 1 byte.
3. O código do usuário aguarda até que o valor de **I2C_STATE** seja alterado para 0. Nesse instante, a EEPROM realiza a leitura/gravação dos dados conforme a solicitação do código do usuário.
4. O código do usuário obtém os dados da mesma região **XDATA**.

Entretanto, temos acesso direto às portas **GPIO RAW_I2C_SCL e RAW_I2C_SDA**, utilizadas internamente pelo protocolo **I2C** e localizadas na região **SFR**, nos endereços **0xfa e 0xfb**, respectivamente. Esse acesso possibilita estabelecer comunicação direta com a EEPROM.

A **EEPROM** organiza seus 256 bytes de dados em 4 bancos, indexados de 0 a 3, cada um contendo 64 bytes de dados. 
O banco 1 (segundo banco) armazena a flag e possui seu bit de segurança ativado. 
O código SystemVerilog da EEPROM contém uma vulnerabilidade durante operações consecutivas de leitura/escrita, pois verifica somente se o estado de segurança do endereço atual é igual ao do endereço seguinte, sem verificar se o endereço é realmente seguro ou não. 
Essa vulnerabilidade não representa um problema significativo quando utilizamos exclusivamente o protocolo I2C conforme especificado. 

Entretanto, como temos acesso direto às portas GPIO, podemos explorar essa falha. A Figura 1 mostra a sequência simplificada usada como referência (adaptada de leesh3288), que parte do endereço 63 e tranca o banco 0; o payload do grupo, na Seção 4.3, usa uma variante equivalente: parte do endereço 0 e tranca todos os bancos.

<img width="350" height="530" alt="image" src="https://github.com/user-attachments/assets/f4a11d67-7933-49c2-8aa1-555ecb92ce7b" />

*Figura 1. Sequência simplificada de transições de `enum i2c_state` na exploração da SecureEEPROM (omitindo estados de ACK). Fonte: adaptado de leesh3288 (2019), com base em `challenge/seeprom.sv`.*

### 4.1. Detalhamento do firmware (`challenge/firmware.c`) e da ligação elétrica

Os registradores mapeados em `challenge/firmware.c` mostram os dois caminhos de comunicação entre o 8051 e a SecureEEPROM.

| Interface | Registradores (8051) | Função |
| --- | --- | --- |
| Controle/Saída | `POWEROFF` (`SFR 0xff`), `CHAROUT` (`SFR 0xfd`) | Encerramento da emulação e saída serial de caracteres |
| Controlador I²C (`I2C-M`) | `XDATA 0xfe00..0xfe0f` (`I2C_ADDR`, `I2C_LENGTH`, `I2C_RW_MASK`, `I2C_ERROR_CODE`, `I2C_DATA[8]`) e `I2C_STATE` (`SFR 0xfc`) | Transações I²C encapsuladas (máximo de 8 bytes, sempre encerradas com `STOP`) |
| Pinos brutos (GPIO) | `RAW_I2C_SCL` (`SFR 0xfa`), `RAW_I2C_SDA` (`SFR 0xfb`) | Controle elétrico direto das linhas de clock e dados do barramento I²C |

Antes de passar o controle ao *usercode*, a função `main()` de `challenge/firmware.c` executa quatro etapas e encerra a emulação.

```c
void main(void) {
  write_flag();     // grava FLAG[i] na SecureEEPROM a partir do endereço 64 (banco 1)
  secure_banks();   // seeprom_secure_banks(0b0010) -> trava o banco 1
  remove_flag();    // sobrescreve FLAG[i] = '\0' na memória XDATA 0xff00 do 8051
  write_welcome();  // grava "Hello there." no endereço 0 (banco 0, desprotegido)
  POWEROFF = 1;
}
```

Primeiro, `write_flag()` grava a flag a partir do endereço `64` (banco 1) e lê os bytes de volta para validar a escrita. Depois, `secure_banks()` envia `0b01010010` (`SEEPROM_I2C_ADDR_SECURE | 0b0010`), ativa o bit `1` de `mem_secure` para travar o banco 1 e confirma que leituras diretas em `64 + i` falham. Em seguida, `remove_flag()` sobrescreve a flag na memória `XDATA 0xff00` do 8051. Por fim, `write_welcome()` grava `"Hello there."` no endereço `0` (banco 0) e encerra o firmware com `POWEROFF = 1`.

O controlador `I2C-M` não permite a exploração porque toda transação iniciada com `I2C_STATE = 1` termina com `STOP`, que zera `i2c_address_valid`. Já os pinos `RAW_I2C_SCL` e `RAW_I2C_SDA` permitem utilizar *bit-banging* e enviar ***Repeated START*** (um novo `START` sem que o `STOP` seja emitido anteriormente). A Figura 2 compara os dois caminhos.

![Arquitetura do Flagrom, Controlador I2C-M vs. Pinos GPIO RAW_I2C](assets/arquitetura-8051-seeprom.svg)

*Figura 2. Arquitetura do desafio Flagrom comparando o controlador I²C-M e os pinos GPIO brutos (`RAW_I2C_SCL` e `RAW_I2C_SDA`) conectados à SecureEEPROM. Fonte: Próprio autor, com auxílio de IA generativa, com base em `challenge/firmware.c` e `challenge/seeprom.sv`.*

No nível elétrico, o 8051 (mestre) e a SecureEEPROM (escravo) usam o padrão I²C em **dreno aberto (*open-drain* / *wired-AND*)**, com resistores de *pull-up* ligados em `VCC` e um `GND` comum. A Figura 3 mostra essa ligação com as portas reais de `seeprom.sv` (`i_i2c_scl`, `i_i2c_sda`, `o_i2c_sda` e `i_clk`) e as formas de onda de `START`, *Repeated START* e `STOP`.

![Ligação elétrica I2C entre o microcontrolador Intel 8051 e a SecureEEPROM](assets/ligacao-eletrica-i2c.svg)

*Figura 3. Esquema elétrico da ligação I²C em dreno aberto (*open-drain*) entre o microcontrolador Intel 8051 e a SecureEEPROM, incluindo resistores de pull-up, GND comum e diagrama de tempos. Fonte: Próprio autor, com auxílio de IA generativa, com base em NXP UM10204 e `challenge/seeprom.sv`.*

### 4.2. Análise da SecureEEPROM (`challenge/seeprom.sv`) e da vulnerabilidade na FSM

A memória `seeprom` possui `256` bytes divididos em `4` bancos de `64` bytes, controlados pela máscara de `4` bits `mem_secure`. A verificação de segurança dos endereços e os prefixos do byte de controle são declarados da seguinte forma em `challenge/seeprom.sv`.

```systemverilog
logic [255:0][7:0] mem_storage;
logic [3:0] mem_secure;

wire i2c_address_secure = mem_secure[i2c_address / 64];
wire i2c_next_address_secure = mem_secure[(i2c_address + 1) / 64];

`define I2C_CONTROL_EEPROM 4'b1010
`define I2C_CONTROL_SECURE 4'b0101
```

O byte de controle (`i2c_control`) aceita dois prefixos de 4 bits.
- **`4'b1010` (`I2C_CONTROL_EEPROM`)** acessa a memória. O último bit (`i2c_control_rw`) escolhe escrita ou carga de endereço (`0`) e leitura (`1`).
- **`4'b0101` (`I2C_CONTROL_SECURE`)** trava bancos por meio de um `OR` bit a bit (`mem_secure <= mem_secure | i2c_control_bank`). Depois de travado, um banco só é liberado após um reset.

Ao término do firmware, `mem_secure` assume o valor `4'b0010` (banco 1 protegido e bancos 0, 2 e 3 liberados). A Figura 4 apresenta a máquina de estados completa de `challenge/seeprom.sv`, destacando em vermelho e âmbar as **duas falhas lógicas** combinadas.

![Diagrama da máquina de estados finitos da SecureEEPROM em seeprom.sv](assets/fsm-seeprom.svg)

*Figura 4. Máquina de estados finitos (FSM) completa da SecureEEPROM, destacando as duas falhas lógicas combinadas e as transições globais de `STOP` e Repeated START. Fonte: Próprio autor, com auxílio de IA generativa, com base em `challenge/seeprom.sv`.*

#### Falha 1 (`i2c_address_valid` sobrevive a *Repeated START* e a `I2C_CONTROL_SECURE`)

No estado `I2C_LOAD_ADDRESS`, se o endereço recebido está em um banco livre (`!i2c_address_secure`), a FSM ativa `i2c_address_valid <= 1`.

```systemverilog
I2C_LOAD_ADDRESS: begin
  if (i2c_address_bits == 8) begin
    if (i2c_address_secure) begin
      i2c_address_valid <= 0;
      i2c_state <= I2C_NACK;
    end else begin
      i2c_data_bits <= 0;
      i2c_address_valid <= 1;
      i2c_state <= I2C_ACK_THEN_WRITE;
    end
  end
  ...
end
```

O problema aparece quando iniciamos uma leitura, executamos `I2C_CONTROL_SECURE` ou enviamos `START`/`STOP`.

```systemverilog
// Em I2C_LOAD_CONTROL
if (i2c_control_rw) begin
  if (i2c_address_valid) begin          // Nao revalida !i2c_address_secure
    i2c_data_bits <= 0;
    i2c_state <= I2C_ACK_THEN_READ;
  end else begin
    i2c_state <= I2C_NACK;
  end
end
...
`I2C_CONTROL_SECURE: begin
  mem_secure <= mem_secure | i2c_control_bank;  // Atualiza mem_secure sem zerar i2c_address_valid
  i2c_state <= I2C_ACK;
end

// Ao final do always_ff
if (i2c_stop) begin
  i2c_address_valid <= 0;
  i2c_state <= I2C_IDLE;
end else if (i2c_start) begin
  i2c_state <= I2C_START;               // Repeated START mantem i2c_address_valid
end
```

Se carregarmos um endereço válido no banco 0 (`i2c_address_valid = 1`) e travarmos o banco 0 com `I2C_CONTROL_SECURE` sem emitir `STOP`, o endereço permanece marcado como válido mesmo estando em uma região protegida. Ao iniciar uma nova leitura com *Repeated START*, a FSM aceita a operação sem revalidar `i2c_address_secure`.

#### Falha 2 (comparação de igualdade na travessia de banco)

Em leituras sequenciais no estado `I2C_READ`, depois de enviar os 8 bits do endereço atual, o circuito decide se avança `i2c_address`.

```systemverilog
if (i2c_data_bits == 8 && i2c_scl_state == I2C_SCL_RISING) begin
  i2c_data_bits <= 0;
  if (i2c_address_secure == i2c_next_address_secure) begin
    i2c_address <= i2c_address + 1;
    i2c_state <= I2C_ACK_THEN_READ;
  end else begin
    i2c_state <= I2C_NACK;
  end
end
```

A mesma comparação aparece em `I2C_WRITE`, que grava o byte e transiciona para `I2C_ACK_THEN_WRITE`; o ataque descrito aqui usa o caminho de leitura.

O projeto assumiu que toda leitura começaria em um endereço livre (`i2c_address_secure == 0`). Nesse caso, ao atingir o limite entre o endereço `63` (banco 0, valor `0`) e o endereço `64` (banco 1, valor `1`), a verificação `0 == 1` resultaria em falso e encerraria a leitura com `I2C_NACK`.

Combinando esse comportamento com a **Falha 1**, podemos travar todos os bancos (`mem_secure = 4'b1111`) no meio da transação sem emitir `STOP`. Assim, tanto o banco 0 quanto o banco 1 passam a ter o bit de segurança igual a `1`. Ao avançar de `63` para `64`, a condição `i2c_address_secure == i2c_next_address_secure` resulta em **`1 == 1` (verdadeiro)**, permitindo que a leitura prossiga pelo banco 1 e extraia toda a flag.

### 4.3. Construção da exploração via *bit-banging* I²C (`solver/payload.c`)

A Figura 5 compara a **escrita normal**, a **leitura normal** (liberada no Banco 0 e bloqueada no Banco 1), o **ataque** e o **sinal elétrico bit a bit nas linhas `SCL` e `SDA`**.

![Comparação didática de escrita I2C, leitura permitida/bloqueada, ataque e formas de onda elétricas SCL e SDA](assets/leitura-escrita-e-ataque.svg)

*Figura 5. Comparação entre escrita I²C, leitura permitida no Banco 0, leitura bloqueada no Banco 1, ataque com Repeated START e formas de onda elétricas bit a bit nas linhas `SCL` e `SDA`. Fonte: Próprio autor, com auxílio de IA generativa, com base em `challenge/seeprom.sv`, `solver/payload.c` e NXP UM10204.*

O payload em `solver/payload.c` implementa manualmente as primitivas do I²C (`i2c_open`, `i2c_close`, `i2c_put_byte` e `i2c_get_byte`), manipulando diretamente `I2C_SCL` (`0xfa`) e `I2C_SDA` (`0xfb`). O `START` e o *Repeated START* ocorrem na borda de descida de `SDA` com `SCL = 1`, enquanto o `STOP` ocorre na borda de subida de `SDA` com `SCL = 1`.

A Figura 6 compara **`START`** (a partir do repouso `SCL=1, SDA=1`), **`STOP`** (emitido pelo controlador `I2C-M`, que encerra a transação e zera `i2c_address_valid`) e ***Repeated START*** (gerado em `i2c_open()`, que eleva `SDA` com `SCL=0` para evitar `STOP` e mantém `i2c_address_valid = 1`).

![Comparação elétrica entre START, STOP e Repeated START nas linhas SCL e SDA](assets/stop-vs-repeated-start.svg)

*Figura 6. Comparação elétrica em grade uniforme de clock entre as condições `START`, `STOP` e Repeated START nas linhas `SCL` e `SDA`. Fonte: Próprio autor, com auxílio de IA generativa, com base em `solver/payload.c` e NXP UM10204.*

A tabela abaixo resume a sequência executada na função `main()` de `solver/payload.c` e o estado interno da SecureEEPROM em cada passo.

| Passo | Sequência I²C enviada pelo payload | `mem_secure` | `i2c_address` | `i2c_address_valid` | Efeito na FSM |
| --- | --- | --- | --- | --- | --- |
| 1 | `START` → `0b10100000` (escrita) → `0x00` | `0010` | `0` (banco 0) | `0 → 1` | Banco 0 está livre, então o endereço `0` é aceito e marcado como válido |
| 2 | `Repeated START` → `0b10100001` (leitura) → lê 1 byte com `ACK` | `0010` | `0 → 1` | `1` | Inicia leitura no banco 0 e avança o ponteiro interno sem `STOP` |
| 3 | `Repeated START` → `0b01011111` (`SECURE \| 0b1111`) | `0010 → 1111` | `1` | `1` *(preservado)* | Tranca todos os bancos e **não** zera `i2c_address_valid` |
| 4 | `Repeated START` → `0b10100001` (leitura) → loop `addr = 1..127` | `1111` | `1 → 63 → 64 → ...` | `1` | Volta para `I2C_READ`, descarta o banco 0 (`1..63`), cruza `63 → 64` porque `1 == 1` e imprime a flag via `CHAROUT` (`0xfd`) até `'\0'` |
| 5 | `STOP` → `POWEROFF = 1` | `1111` | n/a | `1 → 0` | Fecha o barramento e encerra o emulador (`Clean exit.`) |

A Figura 7 resume a sequência da tabela e a evolução dos registradores internos da SecureEEPROM.

![Sequência do ataque via bit-banging I2C no payload do grupo](assets/fluxo-ataque-flagrom.svg)

*Figura 7. Fluxo passo a passo do ataque executado por `solver/payload.c` e evolução dos registradores internos (`mem_secure`, `i2c_address` e `i2c_address_valid`) da SecureEEPROM. Fonte: Próprio autor, com auxílio de IA generativa, com base em `solver/payload.c` e `challenge/seeprom.sv`.*

### 4.4. Proposta de mitigação no hardware

Para corrigir a falha em `challenge/seeprom.sv`, bastam três ajustes na máquina de estados.

1. **Invalidar `i2c_address_valid` sempre que a máscara de segurança for alterada (`I2C_CONTROL_SECURE`)**
   ```systemverilog
   `I2C_CONTROL_SECURE: begin
     mem_secure <= mem_secure | i2c_control_bank;
     i2c_address_valid <= 0;
     i2c_state <= I2C_ACK;
   end
   ```
2. **Validar `!i2c_address_secure` ao iniciar uma leitura (`I2C_LOAD_CONTROL`)**
   ```systemverilog
   if (i2c_address_valid && !i2c_address_secure) begin
     i2c_data_bits <= 0;
     i2c_state <= I2C_ACK_THEN_READ;
   end else begin
     i2c_state <= I2C_NACK;
   end
   ```
3. **Verificar se os bancos estão livres (em vez de comparar igualdade) ao avançar o endereço em `I2C_READ` e `I2C_WRITE`**
   ```systemverilog
   if (!i2c_address_secure && !i2c_next_address_secure) begin
     i2c_address <= i2c_address + 1;
     i2c_state <= I2C_ACK_THEN_READ;  // em I2C_WRITE, use I2C_ACK_THEN_WRITE
   end else begin
     i2c_state <= I2C_NACK;
   end
   ```

No `I2C_WRITE`, a condição é a mesma; muda apenas o estado de destino (`I2C_ACK_THEN_WRITE`).

No nível da arquitetura, convém restringir o acesso de código não privilegiado aos pinos `RAW_I2C_SCL` e `RAW_I2C_SDA`, mantendo apenas o controlador I²C disponível. Essa medida complementa a proteção, mas não substitui a correção da lógica interna da EEPROM.

---

## 5. Estrutura do repositório

```
flagrom-writeup/
├── assets/                   # diagramas vetoriais autorais (arquitetura, ligacao eletrica, FSM, protocolo e ataque)
│   ├── arquitetura-8051-seeprom.svg
│   ├── fluxo-ataque-flagrom.svg
│   ├── fsm-seeprom.svg
│   ├── leitura-escrita-e-ataque.svg
│   ├── ligacao-eletrica-i2c.svg
│   └── stop-vs-repeated-start.svg
├── challenge/                # arquivos originais do desafio
│   ├── firmware.8051         # binario compilado do firmware para o Intel 8051
│   ├── firmware.c            # codigo-fonte do firmware original e configuracao de protecao
│   ├── flagrom               # executavel do simulador de hardware e ambiente do desafio
│   └── seeprom.sv            # descricao em SystemVerilog da memoria SecureEEPROM (FSM)
├── solver/                   # solução desenvolvida pelo grupo
│   ├── payload.c             # codigo 8051 (bit-banging de I2C) que explora a falha
│   ├── exploit.py            # compila o payload, resolve a prova de trabalho e fala com o harness
│   └── .gitignore            # ignora binarios e intermediarios gerados no build
├── .gitignore                # arquivos e artefatos temporarios ignorados pelo Git
└── README.md                 # documentação técnica, análise da vulnerabilidade e write-up
```

---

## 6. Contribuições próprias do grupo

As principais contribuições do grupo foram:
- **Exploração autoral (`solver/payload.c`):** implementação própria, em C para o 8051, das primitivas de comunicação I²C por *bit-banging* (START/STOP, envio e leitura de bytes com ACK/NACK), escritas do zero, sem bibliotecas prontas. O payload encadeia a sequência que explora a falha de revalidação de segurança da SecureEEPROM e já isola a flag na saída: lê em silêncio tudo que antecede o banco protegido e imprime apenas a partir do endereço 64, parando no fim da string.
- **Driver de execução próprio (`solver/exploit.py`):** script que compila o payload (`sdcc` + `makebin`), resolve automaticamente a prova de trabalho (MD5) exigida pelo harness e envia o payload — funcionando tanto contra o binário local quanto contra um serviço remoto.
- **Reprodução em ambiente atual:** adaptação do build do desafio (de 2019) para ferramentas atuais no WSL/Ubuntu, com os ajustes de compatibilidade documentados (Verilator e SDCC) e a extração da flag confirmada de ponta a ponta.
- **Documentação e análise:** este write-up, com a fundamentação teórica, a análise da vulnerabilidade lógica, a proposta de mitigação no hardware e o passo a passo reproduzível.
- **Material visual didático (`assets/`):** criação de seis diagramas vetoriais (`.svg`) com auxílio de IA generativa e revisão técnica dos autores, mostrando a arquitetura 8051 e SecureEEPROM, a ligação elétrica em *open-drain* com resistores de *pull-up*, a máquina de estados completa de `seeprom.sv`, a comparação entre escrita, leitura e ataque, e as formas de onda reais de `START`, `STOP` e *Repeated START* em grade de osciloscópio.

---

## 7. Ambiente, dependências e execução

Esta seção descreve como reproduzir a solução de ponta a ponta. O ambiente usado foi o Ubuntu 26.04, mas uma máquina Windows com WSL também funciona.

### 7.1. Dependências

```bash
sudo apt update
sudo apt install -y build-essential verilator sdcc libssl-dev python3
```

### 7.2. Build do harness

O executável `challenge/flagrom` do handout depende de uma versão antiga da OpenSSL (`libssl.so.1.1`), ausente em distribuições atuais. Por isso, recompilamos o `flagrom` a partir do código-fonte oficial, com pequenos ajustes de compatibilidade (apenas de ferramenta — a lógica do desafio não muda):

1. **Obter o código-fonte oficial:**
```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/google/google-ctf.git
cd google-ctf
git sparse-checkout set 2019/quals/hardware-flagrom
cd 2019/quals/hardware-flagrom/src
```

2. **Em `seeprom.sv` (Verilator atual):**
   - trocar `wire i2c_start;` / `wire i2c_stop;` por `logic i2c_start;` / `logic i2c_stop;`;
   - envolver o bloco `always_comb` que define `i2c_scl_state` com `/* verilator lint_off MULTIDRIVEN */` ... `/* verilator lint_on MULTIDRIVEN */`.

3. **No `Makefile` (nomes de objetos do Verilator atual):**
   - na regra de `libseeprom.a`, usar `obj_dir/Vseeprom__ALL.o` e incluir `verilated_threads.o`;
   - adicionar a regra (com indentação por `<TAB>`):

```makefile
verilated_threads.o: $(VERILATOR)/include/verilated_threads.cpp
	$(CXX) -c $(CPPFLAGS) -o $@ $?
```

4. **Compilar e usar o firmware pré-compilado:**
```bash
make                        # compila o flagrom (a recompilação do firmware.c falha no SDCC atual — esperado)
cp ../attachments/firmware.8051 .
```

### 7.3. Execução da solução

Copie o `flagrom` recém-compilado e o `firmware.8051` para junto do `solver/`, crie uma flag de teste e rode o exploit:

```bash
cp /caminho/para/flagrom solver/
cp /caminho/para/firmware.8051 solver/
cd solver
echo 'CTF{flag_de_teste}' > flag.txt
python3 exploit.py
```

### 7.4. Saída esperada

```text
[recv] What's a printable string less than 64 bytes that starts with flagrom- whose md5 starts with ...?
[pow ] flagrom-...
[recv] What's the length of your payload?
Executing firmware...
[FW] Writing flag to SecureEEPROM...............DONE
[FW] Securing SecureEEPROM flag banks...........DONE
[FW] Removing flag from 8051 memory.............DONE
[FW] Writing welcome message to SecureEEPROM....DONE
Executing usercode...
[FLAG] CTF{flag_de_teste}
[payload] fim.

Clean exit.
```

A linha `[FLAG]` confirma a extração do conteúdo do banco protegido, mesmo após o firmware tê-lo marcado como seguro.


---

## 8. Materiais públicos e referências

- **Google CTF 2019 (repositório oficial `hardware-flagrom`)** https://github.com/google/google-ctf/tree/main/2019/quals/hardware-flagrom
- **SASDF (*Google CTF 2019 Quals, Flagrom Write-up*)** https://sasdf.github.io/ctf/writeup/2019/google/hardware/flagrom/
- **leesh3288 (*GoogleCTF 2019 Quals, Flagrom Write-up*)** https://github.com/leesh3288/CTF/blob/master/2019/GoogleCTF_Quals/flagrom/flagrom_writeup.md
- **DaniloNC (*Google CTF 2019, Flagrom*)** https://github.com/DaniloNC/google-ctf-2019/tree/master/flagrom
- **NXP Semiconductors (*UM10204, I²C-bus specification and user manual*)** (barramento *open-drain*, resistores de *pull-up*, condições `START`, *Repeated START*, `STOP`, `ACK`/`NACK` e requisitos de temporização `SCL`/`SDA`) https://www.nxp.com/docs/en/user-guide/UM10204.pdf
- **SDCC (*Small Device C Compiler*)** (compilação cruzada de C para arquitetura 8051 via `sdcc` e `makebin`) https://sdcc.sourceforge.net/
- **Verilator** (simulador SystemVerilog para C++ usado na compilação de `seeprom.sv` e do harness `flagrom`) https://verilator.org/guide/latest/

---

## 9. Apresentação em slides

🔗 https://canva.link/xvk9tx0a7gb9r39

---




