# Labirinto para Trimui Brick (Knulli + PortMaster)

Versão do Labirinto em LÖVE 11.5, que já vem com o PortMaster. O jogo do navegador continua igual; esta pasta é separada.

## Instalar

1. Abra `labirinto-brick.zip` no computador.
2. Copie `Labirinto.sh` e a pasta `labirinto` para `roms/ports` do cartão do Brick.
3. No Brick, atualize a lista de jogos (Start, Game Settings, Update Gamelists) e abra Ports, Labirinto.

Se o jogo não abrir, atualize o PortMaster e veja o que ficou escrito em `roms/ports/labirinto/log.txt`.

## Botões

| Botão | O que faz |
| --- | --- |
| Direcional | anda e usa as escadas |
| A | tenta abrir a porta ou derrubar o muro ao lado |
| B + direcional | olha em volta |
| X | luneta, depois de achada |
| Y | mapa da cidade, depois dos quatro gatos |
| L1 e R1 | afasta e aproxima |
| Start | pausa, música, sons, jogo novo e sair |
| Select + Start | sai |

A partida é guardada sozinha em `labirinto/conf`.

## Pastas

- `jogo/`: o código em Lua. `sorteio.lua` e `regras.lua` seguem `sorteio.js` e `regras.js` e dão os mesmos labirintos.
- `ferramentas/`: convertem as imagens, os sons e os dados do jogo do navegador.
- `testes/`: comparam as regras com as do original e jogam uma partida inteira sozinhos.
- `pacote/`: o que vai para o cartão, além do jogo.
- `montar.sh`: gera tudo e monta `labirinto-brick.zip`. Precisa de Python (Pillow, NumPy), Node (Playwright com Chrome), ffmpeg e zip.

As pastas `jogo/arte` e `jogo/som` não ficam no repositório, porque `montar.sh` as recria.
