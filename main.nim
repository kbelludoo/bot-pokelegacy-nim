import std/[asyncdispatch, json, os, strutils]
import types, supervisor, dashboard, stealth, mini_ia

const DefaultAccountsExample = staticRead("accounts.example.json")

proc main() {.async.} =
  initStealth()

  echo "================================================================================"
  echo "       ⚡ POKELEGACY ONLINE NATIVE NIM BOT (ZERO-GC & ALTA PERFORMANCE) ⚡"
  echo "================================================================================"

  let configPath = "accounts.json"
  var content = ""
  if fileExists(configPath):
    content = readFile(configPath)
  else:
    echo "Arquivo accounts.json não encontrado. Criando template padrão..."
    writeFile(configPath, DefaultAccountsExample)
    content = DefaultAccountsExample

  let node = parseJson(content)
  var activeConfigs: seq[AccountConfig] = @[]
  let targetAcc = getEnv("ACCOUNT", "")

  for item in node:
    let acc = parseAccountConfig(item)
    if not acc.enabled and acc.id != targetAcc:
      continue
    if targetAcc.len > 0 and acc.id != targetAcc:
      continue
    activeConfigs.add(acc)

  if activeConfigs.len == 0:
    echo "⚠️ Nenhuma conta com 'enabled: true' encontrada em accounts.json."
    echo "Edite accounts.json e habilite sua conta para iniciar o bot."

  let sup = newSupervisor(activeConfigs)
  await sup.startAll()

  let portStr = getEnv("PORT", "3005")
  let port = try: parseInt(portStr) except: 3005

  let server = newWebServer(sup, port)
  asyncCheck server.start()

  # Console Ticker periódico com jitter
  proc tickerLoop() {.async.} =
    var tick = 0
    var miniIa = novaMiniIaPokeLegacy()
    var goldAnterior: int64 = -1
    while true:
      tick += 1
      var totalKills: int64 = 0
      var totalGold: int64 = 0
      var totalExp: int64 = 0
      var paradas = 0
      var somaNivel = 0
      for b in sup.bots:
        totalKills += b.kills
        totalGold += b.gold
        totalExp += b.exp
        somaNivel += b.currentLevel
        if not b.running: inc paradas
      let variacao = if goldAnterior < 0: 0.0
                     else: (totalGold - goldAnterior).float * 15.0
      goldAnterior = totalGold
      # Mini IA especialista: ajusta so o intervalo deste log.
      let medidas = MedidasPokeLegacy(
        contasAtivas: sup.bots.len.float,
        variacaoGoldMin: variacao,
        contasParadas: paradas.float,
        nivelMedio: if sup.bots.len > 0:
                      somaNivel.float / sup.bots.len.float else: 0.0)
      let intervalo = miniIa.intervaloTickerMs(medidas)
      miniIa.registrarResultado(medidas, variacao > 0.0 or paradas == 0)
      echo "[Console Ticker #", tick, "] Contas: ", sup.bots.len, " | Kills: ", totalKills, " | Gold: ", totalGold, " | Exp: ", totalExp
      await jitterSleep(intervalo, 0.20)

  asyncCheck tickerLoop()

  while true:
    await sleepAsync(60000)

waitFor main()
