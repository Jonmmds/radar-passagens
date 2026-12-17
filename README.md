# Radar de Passagens

Planejamento inicial de um radar de preços de passagens aéreas focado em ajudar na dúvida entre comprar agora ou esperar.

## Quem usa a ferramenta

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
