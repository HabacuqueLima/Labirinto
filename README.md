# Labirinto

Jogo de labirinto para o navegador, em tela vertical, em uma cidade histórica cheia de lojas, gente e luzes. Leve a menina de casaco amarelo até a torre do relógio.

- **No celular:** toque na rua ou na escada para onde ela deve ir. Arraste para olhar em volta.
- **No computador:** use as setas do teclado.
- Chaves coloridas abrem as portas da mesma cor. Picaretas derrubam muros de tijolo.
- Há 24 estrelas escondidas, quatro gatos amigos e surpresas nos becos sem saída.

## Como funciona

É uma página estática, sem instalação e sem servidor: basta abrir `index.html` em qualquer hospedagem de arquivos, como o GitHub Pages.

- `index.html` e `jogo.js`: a página, a câmera e os controles.
- `regras.js`: por onde a menina pode andar, portas e muros.
- `gente.js`, `baloes.js`, `cenas.js`, `amigos.js`, `luzes.js`: tudo o que se mexe na cidade.
- `sons.js`: música e efeitos, gerados pelo navegador, sem arquivos de áudio.
- `mapa/`: a cidade (48 imagens de 1000 x 2000 px, em 12 colunas e 4 linhas), as figuras e os dados do jogo.
