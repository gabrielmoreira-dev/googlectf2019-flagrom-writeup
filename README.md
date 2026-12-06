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

**EEPROM** (**Electrically Erasable Programmable Read-Only Memory**), é um tipo de memória não volátil que permite armazenar informações mesmo quando o equipamento está desligado.

No desafio, a memória possui capacidade de 256 bytes, organizados em quatro bancos de 64 bytes cada. A flag é armazenada no segundo banco, a partir do endereço 64.

O firmware aplica um mecanismo de proteção a esse banco, impedindo que seu conteúdo seja acessado pelas operações convencionais de leitura.

**2.3. SecureEEPROM e controle de acesso:**

A **SecureEEPROM** é uma memória simulada que implementa mecanismos de proteção para restringir o acesso a determinadas regiões de armazenamento.

Nesse desafio, a proteção é realizada por meio de indicadores (bits) associados aos bancos de memória. Quando um banco é protegido, o dispositivo deve impedir operações de leitura e escrita não autorizadas.

O aspecto relevante é que a implementação dessa proteção apresenta uma inconsistência na verificação dos endereços durante operações consecutivas de leitura e escrita. Essa falha permite explorar uma situação em que a memória aceita uma operação que deveria ser bloqueada.

**2.4. Protocolo I²C:**

O **I²C (Inter-Integrated Circuit)** é um protocolo de comunicação serial utilizado para conectar componentes eletrônicos, como microcontroladores, sensores e memórias.

A comunicação utiliza duas linhas principais:
- **SCL (Serial Clock)**: responsável pelo sinal de sincronização.
- **SDA (Serial Data**): responsável pela transmissão e recepção dos dados.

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

Em condições normais, o firmware/código do usuário estabelecia comunicação com a **EEPROM** por meio do protocolo **I2C**. 

Esse protocolo segue as etapas descritas abaixo (observe que os detalhes da implementação do emulador foram desconsiderados):
1. O código do usuário configura os dados necessários na região **XDATA**, no endereço **0xfe00**, com tamanho de **0x10 bytes**.
2. O código do usuário configura o sinalizador **I2C_STATE** como 1, localizado na região **SFR**, no endereço **0xfc**, com tamanho de 1 byte.
3. O código do usuário aguarda até que o valor de **I2C_STATE** seja alterado para 0. Nesse instante, a EEPROM realiza a leitura/gravação dos dados conforme a solicitação do código do usuário.
4. O código do usuário obtém os dados da mesma região **XDATA**.

Entretanto, temos acesso direto às portas **GPIO RAW_I2C_SCL e RAW_I2C_SDA**, utilizadas internamente pelo protocolo **I2C** e localizadas na região **SFR**, nos endereços **0xfa e 0xfb**, respectivamente. Esse acesso possibilita estabelecer comunicação direta com a EEPROM.

A **EEPROM** organiza seus 256 bytes de dados em 4 bancos, indexados de 0 a 3, cada um contendo 64 bytes de dados. 
O banco 1 armazena os dados de sinalização e possui seu bit de segurança ativado. 
O código SystemVerilog da EEPROM contém uma vulnerabilidade durante operações consecutivas de leitura/escrita, pois verifica somente se o estado de segurança do endereço atual é igual ao do endereço seguinte, sem verificar se o endereço é realmente seguro ou não. 
Essa vulnerabilidade não representa um problema significativo quando utilizamos exclusivamente o protocolo I2C conforme especificado. 

Entretanto, como temos acesso direto às portas GPIO, podemos explorar essa falha seguindo as etapas apresentadas a seguir (utilizando enum i2c_state, sem o ACK):

<img width="350" height="530" alt="image" src="https://github.com/user-attachments/assets/f4a11d67-7933-49c2-8aa1-555ecb92ce7b" />


---

## 5. Estrutura do repositório

```
flagrom-writeup/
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
- **Documentação e análise:** este write-up, com a fundamentação teórica, a análise da vulnerabilidade lógica e o passo a passo reproduzível.

---

## 7. Materiais públicos e referências

- https://github.com/google/google-ctf/tree/main/2019/quals/hardware-flagrom
- https://sasdf.github.io/ctf/writeup/2019/google/hardware/flagrom/
- https://github.com/leesh3288/CTF/blob/master/2019/GoogleCTF_Quals/flagrom/flagrom_writeup.md
- https://github.com/DaniloNC/google-ctf-2019/tree/master/flagrom

---

## 8. Apresentação em slides

🔗 https://canva.link/xvk9tx0a7gb9r39

## 9. Apresentação da parte prática

Esta seção descreve como reproduzir a solução de ponta a ponta. O ambiente usado foi o Ubuntu 26.04, mas uma máquina Windows com WSL também funciona.

### 9.1. Dependências

```
sudo apt update
sudo apt install -y build-essential verilator sdcc libssl-dev python3
```

### 9.2. Build do harness

O executável `challenge/flagrom` do handout depende de uma versão antiga da OpenSSL (`libssl.so.1.1`), ausente em distribuições atuais. Por isso, recompilamos o `flagrom` a partir do código-fonte oficial, com pequenos ajustes de compatibilidade (apenas de ferramenta — a lógica do desafio não muda):

1. Obter o código-fonte oficial:
```
git clone --depth 1 --filter=blob:none --sparse https://github.com/google/google-ctf.git
cd google-ctf
git sparse-checkout set 2019/quals/hardware-flagrom
cd 2019/quals/hardware-flagrom/src
```

2. Em `seeprom.sv` (Verilator atual):
   - trocar `wire i2c_start;` / `wire i2c_stop;` por `logic i2c_start;` / `logic i2c_stop;`
   - envolver o bloco `always_comb` que define `i2c_scl_state` com `/* verilator lint_off MULTIDRIVEN */` ... `/* verilator lint_on MULTIDRIVEN */`

3. No `Makefile` (nomes de objetos do Verilator atual):
   - na regra de `libseeprom.a`, usar `obj_dir/Vseeprom__ALL.o` e incluir `verilated_threads.o`
   - adicionar a regra:
```
verilated_threads.o: $(VERILATOR)/include/verilated_threads.cpp
	$(CXX) -c $(CPPFLAGS) -o $@ $?
```

4. Compilar e usar o firmware pré-compilado:
```
make                        # compila o flagrom (a recompilação do firmware.c falha no SDCC atual — esperado)
cp ../attachments/firmware.8051 .
```

### 9.3. Execução da solução

Copie o `flagrom` recém-compilado e o `firmware.8051` para junto do `solver/`, crie uma flag de teste e rode o exploit:

```
cp /caminho/para/flagrom solver/
cp /caminho/para/firmware.8051 solver/
cd solver
echo 'CTF{flag_de_teste}' > flag.txt
python3 exploit.py
```

### 9.4. Saída esperada

```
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





