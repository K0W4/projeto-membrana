# Estudo: o que aprender com Vampire Survivors

> 2026-11-29 · Base para decidir o que entra antes do M2 e nos marcos seguintes.
> Inspiração de mecânica, nunca cópia: nenhum nome, arte, número ou texto do jogo vem pra cá.
> A camada de Ordem Paranormal (nomes, rituais, Elementos, lore) é do Kowa; aqui só aparecem "arquétipos" de mecânica.
> Os detalhes do VS são de memória de quem conhece o jogo. Valores exatos não importam: vamos calibrar os nossos em playtest.

## 1. Resumo: o que eu traria (por prioridade)

| # | Ideia | Por quê | Quando |
|---|---|---|---|
| 1 | **Descrição do próximo nível** no level up ("Nível 3: +1 projétil") | Hoje a escolha é às cegas; é a reclamação nº 1 do teu playtest | Antes do M2 |
| 2 | **Itens e passivos visíveis no HUD** (ícone + nível) | Saber o que tu tem sem pausar | Antes do M2 |
| 3 | **Tela de status na pausa** (dano +115%, recarga −20%...) | Entender o build; o VS mostra isso na pausa | Antes do M2 (junto da pausa) |
| 4 | **Cura**: item de cura no mapa + passivo de regeneração | Sem cura, qualquer dano acumula; tu morreu aos 7 min | Antes do M2 |
| 5 | **Passivos de stat global** (quantidade, recarga, área, duração, alcance...) que conversam com as armas | É o motor de build do gênero | Antes do M2 (os 4–5 que já fazem sentido) |
| 6 | **Itens no mapa** (ímã de XP, "granada"/limpa-tela, congelar) vindos de objetos quebráveis | Momentos de alívio e surpresa | Antes do M2 ou M4 |
| 7 | **Baú do chefe/elite** que dá upgrade ou evolução | Recompensa clara; é como o VS entrega evoluções | M4 (quando tiver elites) |
| 8 | **Resultado com dano por arma** | Mostra o que funcionou no build | M2 (tela de resultado) |
| 9 | **Moedas + loja de melhorias permanentes** | Motivo pra jogar de novo; tu pediu | M5 (meta-progressão) |
| 10 | **Reroll / pular / banir** escolhas do level up | Controle do build sem sorte pura | M5 (desbloqueáveis) |

## 2. Como o Vampire Survivors funciona (o que importa pra gente)

### 2.1 Stats de arma
Toda arma é descrita pelos mesmos poucos stats. Os passivos mexem nesses stats **pra todas as armas ao mesmo tempo**:

| Stat | O que faz |
|---|---|
| Dano (Might) | Multiplica o dano |
| Área | Aumenta o tamanho do ataque (raio, comprimento, tamanho do projétil) |
| Velocidade de projétil | Projéteis voam mais rápido e mais longe |
| Duração | Efeitos que ficam na tela (zonas, órbitas) duram mais |
| Quantidade | +1 projétil/golpe por disparo |
| Recarga (Cooldown) | Menos tempo entre disparos |
| Perfuração | Quantos inimigos um projétil atravessa (geralmente por arma, não global) |
| Knockback | Empurra o inimigo |

**Lição principal:** o VS só funciona porque cada arma *usa* vários desses stats, e cada passivo afeta várias armas. Um passivo que não afeta nada do teu build é uma escolha morta.

### 2.2 Level up
- 3 escolhas (4 com sorte alta). Cada carta mostra ícone, nome, "NOVO" ou "Nível N" e **uma linha com o que esse nível muda**. Exemplos: "Dano base +10", "Dispara 1 projétil a mais", "Área +10%".
- Limite de espaços: 6 armas e 6 passivos. Quando os espaços enchem, só aparecem upgrades do que tu já tem. Isso força escolhas.
- Quando tudo está no máximo, a escolha vira ouro ou cura.

### 2.3 Evolução
- A arma no nível máximo **mais um passivo específico** (em qualquer nível) evolui quando tu abre um **baú** que cai de elite ou chefe. O par é fixo e cada arma tem um.
- Há também "uniões" de duas armas que viram uma.
- **Diferença pra nós:** a gente decidiu "qualquer par de itens no máximo, sem baú". O VS usa arma + passivo, e é isso que dá valor aos passivos.
  - **Sugestão:** permitir também receitas arma + passivo. Isso deixa os passivos mais interessantes e encaixa na nossa regra de "um combo por item".
  - **Custo:** precisa ajustar o Loadout, porque hoje a evolução consome as bases, e consumir um passivo apagaria o bônus dele.
  - **Alternativa VS:** o passivo é requisito, mas não é consumido.

### 2.4 Itens no mapa (pickups)
- **Fonte:** inimigos (raros) e **objetos quebráveis** espalhados pelo mapa (tochas/candelabros). Tu quebra e cai algo.
- **Tipos clássicos:**
  - cura (pequena e grande);
  - ímã que puxa todo o XP da tela;
  - "limpa-tela" que mata todos os inimigos comuns visíveis;
  - congelar inimigos por alguns segundos;
  - moedas e sacos de moedas;
  - item de sorte;
  - baú (de elite ou chefe).
- **Ritmo:** os pickups dão picos de alívio no meio da pressão. É o que tu sentiu falta.

### 2.5 Personagens
Cada personagem começa com uma arma e tem um bônus pequeno (ex.: +10% de dano, ou +X de área a cada N níveis). No nosso spec isso já é o **M5**, com as classes Combatente, Especialista e Ocultista.

### 2.6 Meta-progressão (ouro → melhorias permanentes)
- O ouro coletado na run vai pra uma loja ("PowerUps"). Lá tu compra níveis permanentes dos mesmos stats dos passivos (dano, armadura, PV máx, regeneração, recarga, área, velocidade, duração, quantidade, ímã, sorte, crescimento de XP, ganho de ouro, reviver...).
- O preço sobe a cada compra, e dá pra pedir reembolso e redistribuir.
- **No nosso spec:** o M5 já prevê NEX como meta-progressão. Dá pra ter as duas camadas:
  - **NEX desbloqueia conteúdo:** classes, mapas, armas.
  - **Moedas compram stats permanentes.**
  - Ou juntar tudo numa moeda só. É decisão tua (ver §8).

### 2.7 Outros sistemas (pra depois, ou nunca)
- **Sorte:** chance de 4ª escolha e de drops melhores.
- **Maldição:** mais inimigos e mais rápidos, em troca de mais recompensa.
- **Ganho de XP e ganho de ouro.**
- **Reviver:** uma vida extra.
- **Arcanas:** cartas que mudam regras.
- **Limit break:** upgrades depois do nível máximo.
- **Reroll, pular e banir** no level up.

### 2.8 HUD e telas
- **Topo:** barra de XP de ponta a ponta (✓ já temos).
- **Topo à esquerda:** ícones das armas na 1ª linha e dos passivos na 2ª, cada um com seu nível.
- **Centro do topo:** o relógio (✓).
- **Topo à direita:** contagem de abates e de ouro (✓ abates).
- **Barra de PV pequena embaixo do personagem.** Ajuda muito na correria, porque o olho fica no personagem.
- **Pausa:** lista de todos os stats atuais (dano, armadura, regeneração, recarga, área, velocidade, duração, quantidade, ímã, sorte...).
- **Resultado:** tempo, nível, ouro, abates e **dano total por arma**.

## 3. Nossos stats hoje × nossas armas

Fiz isso pra responder tua pergunta: quais passivos fazem sentido com o que a gente tem. ✓ = a arma usa esse stat. Os números vêm dos `.tres` atuais.

| Stat | Pistola | Faca | Cinza Lenta | Ampulheta | Baioneta | Hora Final |
|---|---|---|---|---|---|---|
| Dano | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Recarga (frequência) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Área / tamanho | ✓ (bala) | ✓ (alcance do golpe) | ✓ (cinza) | ✓ (raio) | ✓ (golpe) | ✓ (raio) |
| Quantidade | ✓ | ✗ (golpe único) | ✓ | ✗ | ✓ (tiros) | ✗ |
| Duração | ✓ (vida da bala) | ✗ | ✓ | ✓ | ✓ | ✓ |
| Velocidade de projétil | ✓ | ✗ | ✓ | ✗ | ✓ | ✗ |
| Perfuração | ✓ | — | ✓ (infinita) | — | ✓ | — |
| Custo de SAN | ✗ | ✗ | ✓ | ✓ | ✗ | ✓ |

**O que isso diz:**
- **Recarga, dano e área afetam todas as armas.** São passivos seguros já.
  - Teu exemplo da "velocidade de disparo" com a faca: no VS isso é **recarga**, que vale pra faca também (ela golpeia com mais frequência). O que não faria sentido pra faca é *velocidade de projétil*.
- **Quantidade** hoje só vale pra 2 armas base de 4. Pra o passivo "+1 projétil pra todas as armas" (tua ideia) fazer sentido:
  - **Faca:** +1 golpe (o 2º sai pra trás, ou logo depois do 1º);
  - **Ampulheta:** +1 zona (a extra abre perto de um inimigo).
  - Com isso, todas as armas respondem.
- **Duração** vale pra 3 de 4. A faca não usa, e tudo bem: um passivo precisa afetar várias armas, não todas.
- **Velocidade de projétil** vale só pra 2 de 4. Eu juntaria em **"Alcance"** (velocidade + vida do projétil), pra não ficar um passivo fraco. Ou deixaria pra quando houver mais armas de projétil.
- **Custo de SAN** é nosso, não existe no VS. Um passivo que **reduz o custo dos rituais** é uma ótima marca de identidade. O mesmo vale pra **SAN máxima**.

**Regra que proponho** (dá pra testar automaticamente, como fizemos com "um combo por item"):
> Todo passivo precisa afetar pelo menos 2 das armas base que existem no jogo.

Opcional: o level up só oferece um passivo se ele afeta alguma arma que tu tem.

## 4. Passivos: proposta

Os nomes ficam contigo. Os arquétipos e efeitos são sugestões; os valores calibramos em playtest.

| Arquétipo | Efeito (por nível) | Já temos? | Afeta |
|---|---|---|---|
| Dano de armas | +10% dano (armas) | ✓ | Pistola, Faca, Baioneta |
| Dano de rituais | +10% dano (rituais) | ✓ | Cinza, Ampulheta, Hora Final |
| Frequência | −8% recarga | **novo** | todas |
| Área | +10% área | **novo** | todas |
| Quantidade | +1 projétil/golpe/zona (nos níveis 2 e 4, por ex.) | **novo** (tua ideia) | todas, depois do ajuste da Faca e da Ampulheta |
| Duração | +10% duração | **novo** | Pistola, Cinza, Ampulheta, Baioneta, Hora Final |
| Alcance | +10% velocidade e vida de projétil | **novo** (opcional) | Pistola, Cinza, Baioneta |
| Concentração (custo de SAN) | −8% custo de SAN | **novo** (nosso) | rituais |
| SAN máxima | +20 SAN máx | **novo** (nosso) | rituais |
| Regeneração de SAN | +0,5 SAN/s | ✓ | rituais |
| PV máximo | +20 PV máx | ✓ | sobrevivência |
| Regeneração de PV | +0,3 PV/s | **novo** (tu pediu) | sobrevivência |
| Armadura | −1 dano recebido por golpe | **novo** | sobrevivência |
| Ímã | +raio de coleta | ✓ | economia |
| Velocidade | +8% movimento | ✓ | mobilidade |
| Crescimento | +8% XP | **novo** (M5, junto com NEX) | economia |
| Sorte / Ganância | drops melhores, +moedas | **depois** (M5) | economia |

**Limite de espaços:** sugiro 6 armas/rituais + 6 passivos, como o VS. Com 12 passivos no jogo, o limite cria escolhas de build.

## 5. Armas e rituais: arquétipos que funcionam

O VS tem uns 10 "padrões de ataque" que cobrem o gênero. Abaixo, cada padrão, o que a gente já tem e uma *sugestão de encaixe* em Elemento. Tu decide os nomes e se o Elemento faz sentido na lore.

| Padrão de ataque | Exemplo no VS | Nosso equivalente / sugestão |
|---|---|---|
| Tiro no mais próximo | varinha mágica | ✓ **Pistola** |
| Golpe horizontal na frente | chicote | ✓ **Faca** |
| Projéteis na direção em que tu anda | faca de arremesso | arma comum (ex.: arremessáveis) |
| Arco pra cima, cai com dano alto | machado | arma comum pesada |
| Bumerangue (vai e volta) | cruz | arma comum ou ritual |
| Objetos orbitando o personagem | bíblia | ritual (selos/símbolos girando) |
| Aura de dano em volta, com empurrão | alho | ritual de Sangue ou Medo (presença que fere) |
| Poças/zonas nos inimigos | água benta | ✓ parecido com a **Ampulheta** (mas lá a zona nasce no jogador) |
| Raios aleatórios na tela | anel de relâmpago | ritual de **Energia** (natural pra lore) |
| Projétil que ricocheteia nas bordas | runetracer | ritual de **Energia** ou **Conhecimento** |
| Limpa-tela periódico | pentagrama | ritual caro (custo alto de SAN) |
| Congelar/parar inimigos | relógio | ritual de **Morte** (tempo) |
| Escudo/invulnerabilidade curta | louro | ritual defensivo |
| Companheiro que ataca sozinho | pássaros | ritual (entidade aliada?), a avaliar na lore |
| Lança-chamas / cone | — | arma comum (ex.: sinalizador) ou ritual de Sangue |

**Pros 4 mapas do M4:** cada Elemento pede 2–3 rituais próprios. Os padrões acima já dão variedade suficiente:
- **Energia:** raios e ricochete.
- **Conhecimento:** órbita de símbolos e "ver" ou marcar alvos.
- **Sangue:** aura, roubo de vida e cone.
- **Morte:** tempo, congelar e decadência (já temos Cinza e Ampulheta).

## 6. Itens no mapa: proposta

| Arquétipo | Efeito | Como aparece |
|---|---|---|
| Cura pequena | +30 PV | objetos quebráveis, raro de inimigos |
| Cura grande | PV cheio | raro, de objetos quebráveis |
| Ímã | puxa todo o resíduo da tela | objetos quebráveis |
| "Granada" / explosão | dano alto em área em volta do jogador (tua ideia) | objetos quebráveis |
| Congelar | inimigos parados por 5 s | raro |
| Moedas | moeda pra loja permanente | inimigos e objetos (quando a loja existir) |
| Baú | escolhe upgrade ou evolução | elites e chefe |

**Objetos quebráveis:** no VS são tochas. Pra nós podem ser algo do tema (velas, caixas, destroços), que tu define. Uns poucos aparecem perto do jogador de tempos em tempos e somem se ficarem longe, igual aos inimigos reciclados.

## 7. HUD e telas: proposta

- **Ícones de armas e passivos** no canto superior esquerdo, com o nível de cada um.
  - No M1 não temos ícones, então começo com **siglas e cor** (ex.: "PIS 3"). Os ícones entram com os artistas no M3.
- **Barra de PV pequena embaixo do personagem**, além da barra do topo.
- **Level up com a descrição do próximo nível.**
  - O texto sai dos próprios dados ("Nível 3: +4 dano, −0,08 s recarga, +1 projétil"), então não tem como ficar desatualizado. Isso resolve também a nota da revisão sobre descrições de passivos com números fixos.
- **Pausa** (M2) com a lista de status completa.
- **Resultado** (M2) com dano total por arma.

## 8. Decisões pra ti

1. **Fechar o M1** (critério: run de 20 min até o chefe; tu morreu aos 7):
   - (a) tu joga com `?speed=4` até o chefe e eu fecho; ou
   - (b) fecho já, porque os testes cobrem chefe, vitória e derrota; ou
   - (c) ajusto a dificuldade antes.
2. **Onde entra isto:**
   - (a) um marco curto **M1.5 "Clareza e itens"** antes do M2: §1 itens 1–6;
   - (b) dentro do M2;
   - (c) dividir: informação no M2, conteúdo no M4.
3. **Cura:** item no mapa, passivo de regeneração, cura ao subir de nível, roubo de vida (pode mais de um).
4. **Evolução arma + passivo** (estilo VS), além de arma+arma e ritual+ritual: sim ou não? Se sim, o passivo é consumido ou só é requisito?
5. **Limite de espaços** (6 armas + 6 passivos): sim ou não?
6. **Moedas + loja permanente** junto com o NEX do M5, ou uma moeda só?
7. **Quantidade na Faca e na Ampulheta** (2º golpe e 2ª zona) pra que o passivo de quantidade faça sentido: aprova?

## 9. Decisões do Kowa (2026-11-29)

1. **Fechar o M1:** o Kowa joga com `?speed=4&fps` até o chefe e, vendo vitória ou derrota funcionando, o M1 fecha.
2. **Marco:** novo marco **M1.5 "Clareza e itens"** antes do M2, com os itens 1–6 do §1.
3. **Cura:** item de cura no mapa, passivo de regeneração e cura ao subir de nível. Rituais podem curar também (ex.: um ritual que rouba vida, a definir na lore).
4. **Evolução arma + passivo:** **não**. Evoluções continuam só entre armas e rituais.
5. **Espaços:** **6 armas/rituais + 6 passivos**. Quando enchem, só aparecem upgrades do que tu já tem.
6. **Meta:** **moedas da run compram stats permanentes**; **NEX desbloqueia conteúdo** (classes, mapas, armas). Fica no M5.
7. **Quantidade:** a Faca ganha um 2º golpe (pra trás) e a Ampulheta ganha uma zona extra perto de um inimigo, então "+1 projétil" vale pra todas as armas.
8. **Regra dos passivos:** todo passivo afeta pelo menos 2 armas base (teste automático), e o level up só oferece um passivo se ele afeta alguma arma que tu tem.
