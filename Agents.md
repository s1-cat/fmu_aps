# Agents.md

## Projeto
App de agendamento para localizar ips e macs usando celulares conectados em p2p

## Stack
- flutter
- dart
- Drift
- flutter_bluetooth_serial  
- flutter_p2p_engine: 1.3.0
- wifi_flutter
- flutter_bluetooth_serial



## Estrutura de Pastas
lib/
  core/              # helpers, utilitários e constantes 
  widgets/           # componentes reutilizáveis globais 
  features/          # rotas e lógica por funcionalidade 
    auth/
      presentation/  # telas e widgets da feature
      domain/        # modelos e entidades
      data/          # repositórios e data sources
    home/
      presentation/
      domain/
      data/
  services/          # integrações com backend/API 
assets/
  data/              # JSONs e arquivos estáticos 


## Convencoes
- Componentes: PascalCase, um por arquivo
- Nunca usar nada que nao seja dart ou flutter 

## Padroes de Codigo
- de preferencia para opicoes nativas do android ou ios
- Somente p2p para comunicaco entre os dispositivos

## O que NAO fazer
- Nao instalar dependencias sem perguntar
- Nao usar outras linguagens alem de dart ou flutter 
- Nao adicionar opicoes sem perguntar
- Nao criar arquivos fora da estrutura definida
- Nao usar console.log em producao
