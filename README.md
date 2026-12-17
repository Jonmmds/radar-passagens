# Radar de Passagens

## O que esse projeto faz

Este projeto guarda o histórico de preços de rotas aéreas em um banco SQLite local e compara o valor mais recente com a média histórica daquela rota, mostrando se a passagem está barata, normal ou cara. A ideia é ajudar na dúvida entre comprar agora ou esperar sem precisar conferir vários sites todo dia.

Exemplo prático do que o usuário vê ao consultar uma rota:

```text
Rota: GRU -> GIG | Preço atual: R$ 643,07
Média histórica: R$ 755,72 (-14,9%) | Status: Bom preço (abaixo do normal)
Menor valor recente: R$ 574,16 | Tendência: estável nos últimos dias
```

## Quem é o usuário

Dois perfis sentem essa dor de perto. O primeiro é o viajante ocasional, alguém com orçamento mais apertado que viaja a lazer ou para visitar família, não acompanha preços de voo todo dia e trava na hora de decidir se o valor de hoje vale a pena. O segundo é quem trabalha vendendo viagens para clientes e precisa conferir rápido se uma tarifa está boa para montar um orçamento seguro.

## O que essa pessoa quer saber ao abrir a tela

Ao buscar uma rota, ela precisa bater o olho e encontrar três respostas rápidas:

- O preço de hoje comparado com a faixa normal daquela rota, parecido com a barra de baixo, normal e alto que o Google Voos usa.
- Se o valor vem subindo ou caindo no histórico recente.
- Qual foi o menor preço registrado recentemente para ter uma referência concreta.

## O que é um "bom preço" e por quê

Como conceito, um bom preço é um valor claramente abaixo da faixa que aquela rota costuma custar em condições e época parecidas, seguindo a lógica do Google Voos. Comparar com cenários parecidos faz sentido porque um voo em véspera de feriado pode estar com ótimo valor para aquela data mesmo custando mais do que num mês parado.

Para transformar isso em um critério objetivo neste início, a regra fica simples de calcular e explicar: comparar o preço atual com a média histórica da rota usando uma margem de 10%. Mais de 10% abaixo da média conta como bom preço, entre 10% abaixo e 10% acima fica como normal, e mais de 10% acima conta como caro. Também vale exigir um número mínimo de registros antes de dar o veredito, para não enganar o usuário quando ainda houver poucos dados daquela rota.

## O que pode dar errado se a ferramenta errar

Se a ferramenta disser que um preço está ótimo quando na verdade está caro, o viajante perde dinheiro achando que fez bom negócio, quem vende viagens passa um orçamento ruim para o cliente e ambos perdem a confiança no radar na hora. O erro oposto também prejudica: chamar uma tarifa boa de cara faz a pessoa esperar demais, o voo subir de faixa e a oportunidade passar. Por isso a tela precisa deixar transparente de onde veio o aviso, mostrando a faixa típica e o histórico usado na comparação.

## Modelagem do banco de dados


Para organizar o histórico sem repetir informações fixas em toda linha, o banco foi desenhado em três tabelas ligadas em cadeia (`rotas -> voos -> precos`):

- **`rotas`:** `id` (PK), `origem`, `destino`
- **`voos`:** `id` (PK), `rota_id` (FK para `rotas.id`), `companhia`, `numero_voo`
- **`precos`:** `id` (PK), `voo_id` (FK para `voos.id`), `data`, `preco`

```text

rotas (1) ----< (N) voos (1) ----< (N) precos

```

Uma rota pode ter vários voos de companhias diferentes, e cada voo acumula vários registros de preço ao longo dos dias. Usando chaves estrangeiras (`rota_id` e `voo_id`), evitamos repetir origem, destino, companhia e número do voo em cada coleta diária, o que reduz erros de digitação e facilita consultas e atualizações. Como a tabela `voos` usa um `id` próprio como chave primária, mesmo quando um `numero_voo` se repete em rotas diferentes nos dados fictícios, cada registro fica separado sem conflito.
