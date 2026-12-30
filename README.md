# PokeLegacy Online Native Nim Bot (Zero-GC & Ultra-Light)

Bot autônomo multi-contas de alta performance para o jogo **PokeLegacy Online**, reescrito em **Nim 2.2** com gerenciamento de memória ORC (`--mm:orc`), consumo ultra-baixo de RAM (< 10MB) e 100% de paridade com as versões em Go e Rust.

## Funcionalidades
- **Gestão Multi-Contas**: Execução assíncrona de todas as contas configuradas em `accounts.json`.
- **Autenticação e Sessão**: Validação via `/api/me` e `/api/login` com cabeçalhos e device UUID nativos.
- **Ciclo de Caça Contínuo**: Simulação e envio de abates e coleta periódica.
- **Furtividade Anti-Detecção**: Jitter orgânico contínuo em todos os loops e pausas de pacing humano.
- **Dashboard e API HTTP**: Endpoint `/api/status` na porta 3005 com métricas em tempo real.

## Compilação

### Linux (Cross-compilação com Zig):
```bash
nim c --os:linux --cpu:amd64 --gcc.exe:zigcc-linux-gnu.bat --gcc.linkerexe:zigcc-linux-gnu.bat -d:ssl -d:release -o:bot-pokelegacy-linux-nim main.nim
```

### Windows:
```bash
nim c -d:ssl -d:release -o:bot-pokelegacy-nim.exe main.nim
```

## Mini IA especialista neste programa

Este programa tem uma mini IA dentro dele (`mini_ia.nim`), especialista somente nele: nao conversa, nao sabe do mundo e nao muda nenhuma regra do programa. Ela le medidas internas e ajusta o intervalo do ticker de console (log), dentro do limite 2000..20000 ms (padrao 4000 sem dados, comportamento atual preservado). Pesos ternarios -1/0/+1 (1,58 bit, empacotados 5 por byte), inferencia por soma/subtracao e aprendizado com o resultado do ajuste (`registrarResultado`). Teste: `nim c --mm:orc -d:release -r testar_mini_ia.nim`.

Log persistente da mini IA: cada aprendizado (`registrarResultado`) anexa uma linha legivel em `mini_ia.log` no diretorio de trabalho, no formato `ts=<epoch> entradas=<csv normalizado> ajuste=<saida> resultado=bom|ruim pesos=<hex ternario> sombra=<csv>`, sem segredo nem dado de conta. Ao iniciar, ela rele a ultima linha valida e retoma pesos e sombra, entao nao perde o que coletou ao reiniciar; apagar `mini_ia.log` zera o aprendizado. O caminho e parametrizavel em `novaMiniIaPokeLegacy(caminho)` e `""` desliga o log.
