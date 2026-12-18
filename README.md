# House — Tradução PT-BR (fã)

Tradução não oficial para **português do Brasil** do jogo de terror [House](https://store.steampowered.com/app/1444350/House/), da Bark Bark Games.

Compatível com a **versão 1.5.1 da Steam** (Windows).


## O que está traduzido

- Diálogos de todos os personagens (mais de 1.400 textos)
- Diários da Tabby e da Melody, com os títulos das páginas
- Textos dos finais e créditos
- Menus, opções, tela de morte e textos dos botões (Falar, Pegar, Ler...)
- Tutoriais e telas com texto em imagem
- Fontes com acentos (á, ç, ã, é...)

Ficaram em inglês, de propósito: "Game Over", nomes de teclas (Space, TAB, Shift, ESC), o "pm" do relógio, "Play/Stop" da flauta e os valores de gráficos (Low/Medium/High).

## Download

Baixe o arquivo `House-PTBR.zip` na aba **[Releases](../../releases)**.

## Como instalar

1. Extraia a pasta `House-PTBR` (o jeito mais fácil é dentro da pasta do jogo: Steam → botão direito no House → Gerenciar → Ver arquivos locais).
2. Feche o jogo.
3. Dê dois cliques em `INSTALAR.bat`.
4. Abra o House pela Steam.

O instalador:
- acha a pasta do jogo sozinho;
- confere se o `House.exe` é o original da versão 1.5.1;
- faz backup de tudo que troca, na pasta `_backup_traducao`;
- não mexe no seu save.

## Como remover

Dê dois cliques em `DESINSTALAR.bat`, ou use na Steam: Propriedades → Arquivos instalados → Verificar integridade dos arquivos.

## Problemas comuns

| Problema | Solução |
|---|---|
| "Este House.exe não é a versão esperada" | Verifique a integridade dos arquivos na Steam e rode o instalador de novo. Se o jogo foi atualizado, aguarde uma versão nova da tradução. |
| Antivírus reclamou do `House.exe` | Falso positivo: o exe foi modificado (só os textos). Restaure da quarentena e adicione a pasta do jogo nas exclusões. |
| O Windows avisou sobre o `.bat` | "Mais informações" → "Executar assim mesmo". O `.bat` só chama `arquivos/instalar.ps1`, que dá pra ler no Bloco de Notas. |
| A tradução sumiu depois de uma atualização | A Steam trocou o exe pelo original. Rode o `INSTALAR.bat` de novo. |

## Como funciona

O jogo foi feito no Stencyl (Haxe/OpenFL) e os textos ficam dentro do próprio `House.exe`. A tradução:

- coloca as frases em português numa seção nova do exe e redireciona o código para elas, ajustando o tamanho de cada frase;
- desenha as letras acentuadas nas fontes do jogo, no lugar de símbolos que o jogo nunca usa (assim o texto continua ASCII e o jogo não se confunde);
- redesenha as imagens que têm texto.

Este repositório **não contém o jogo**: o instalador aplica só as diferenças (`House.exe.ptbr-patch`) em cima de uma cópia original.

## Créditos

- Jogo: **Bark Bark Games** (Chris Rats & Isaac Nite). Todos os direitos do jogo pertencem a eles. [Compre o jogo na Steam](https://store.steampowered.com/app/1444350/House/).
- Tradução: **[Renan](https://steamcommunity.com/id/_renan/)**

Achou um erro de tradução ou um texto cortado? Abra uma *issue* com um print e o ponto do jogo.
