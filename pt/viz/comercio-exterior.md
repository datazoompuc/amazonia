---
layout: default
title: Comércio Exterior
lang: pt
description: "Comércio exterior na Amazônia Legal: valor e quantidade exportados por município, produto e país de destino"
---

<link rel="stylesheet" href="style.css">

<h1 class="title-about">Comércio Exterior</h1>

<p class="text-center viz-intro">
  Explore as exportações da Amazônia Legal de 1997 a hoje: ranking de municípios,
  composição por categoria de produto, variação entre dois anos, tendências,
  comparação livre e mapa. Alterne entre <strong>valor</strong> em dólares e
  <strong>quantidade</strong> em quilos, e recorte por município, produto ou país de destino.
</p>

<!-- O app estático, servido pelo GitHub Pages do repositório datazoom_viz.
       ?embed=1 esconde o que esta página já mostra: marca, descrição, logo e o
       seletor de idioma (quem troca o idioma aqui é a nav bar, que recarrega a
       página inteira; o do app trocaria só o iframe). -->
<div class="container-fluid p-0">
  <iframe
    class="viz-embed"
    src="{{ site.viz_app_base }}/comex_exp_municipio/?embed=1"
    width="100%"
    frameborder="0"
    allowfullscreen
    loading="lazy"
    title="Comércio exterior na Amazônia Legal — Data Zoom"
  ></iframe>
</div>

<br>
<br>

<div class="container my-4">
  <div class="row">
    <div class="col-md-3" style="text-align:left;">
      <h2 style="font-size:20px;line-height:1.5">
        INFORMAÇÕES SOBRE A BASE DE DADOS UTILIZADA NESSA VISUALIZAÇÃO
      </h2><br><br><br>
    </div>
    <div class="col-md-9">
     <div class="rodape_viz">
      <p>
        Dados coletados e tratados pela <a href="https://www.gov.br/produtividade-e-comercio-exterior/pt-br/assuntos/comercio-exterior/estatisticas/base-de-dados-bruta/" target="_blank" rel="noreferrer noopener">Comex Stat</a>.
        O conjunto de dados Comex reúne dados extraídos do Siscomex (Sistema Integrado de Comércio Exterior), que é um banco de dados
        contendo informações de todos os produtos importados ou exportados do Brasil.
      </p>

      <p>
        <strong>Quer os dados por trás deste gráfico?</strong> Eles saem do nosso pacote
        <strong>datazoom.amazonia</strong>, em <strong>R</strong>. No seu console:
      </p>
      <pre class="dzam-code"><code>install.packages("datazoom.amazonia")

dados &lt;- datazoom.amazonia::load_br_trade(
  dataset     = "export_mun",
  time_period = 1997:2026,
  language    = "pt"
)</code></pre>
      <p>
        O mesmo pacote dá acesso aos outros dados da Amazônia Legal que usamos nas
        visualizações. A lista completa, com exemplos, está em
        <a href="{{ site.baseurl }}/pt/codigos-e-dados/">Códigos e Dados</a>; o código do pacote
        está no <a href="https://github.com/datazoompuc/datazoom.amazonia" target="_blank" rel="noreferrer noopener">GitHub</a>.
      </p>
     <br>
      <p style="background:#f0f0f0;border:1px solid #dbdbdb;border-radius:6px; padding:15px 15px 15px 30px; text-align: justify;">
        <strong>Atenção</strong>: Esta visualização é alimentada por dados tratados através do pacote
        <code class="code_viz">datazoom.amazonia</code> no <code class="code_viz">R</code> (função <code class="code_viz">load_br_trade()</code>)
        e está sujeita a erro diante de alterações nas fontes externas. O ano mais recente pode estar incompleto, e nesse caso o app
        marca quantos meses já foram publicados. Caso o usuário identifique alguma discrepância de informação, solicitamos que reporte nos
        <a href="https://github.com/datazoompuc/datazoom.amazonia/issues" target="_blank" rel="noreferrer noopener">Issues do GitHub</a>.
      </p>
     </div>
   </div>
  </div>
</div>

<!-- O app é um painel com barra lateral: precisa de altura, não da faixa de 800px
     que as visualizações antigas usavam. vh para preencher a tela, com um piso para
     telas baixas. -->
<style>
  /* mesmo bloco de código usado em Códigos e Dados */
  .dzam-code { background:#f6f8fa; border:1px solid #e1e4e8; border-radius:8px; padding:12px; overflow:auto; }
  /* O cabeçalho desta página disputa altura com o painel. Ver amazonia#20.
     Os 180px aqui eram um chute, e errado: nav bar, título e parágrafo somavam
     340px, e o min-height de 760px ainda ganhava do cálculo em qualquer tela
     com menos de ~940px de altura. Num MacBook Air isso dava um quadro de
     760px com 440px visíveis, e a página rolando 1200px.

     Agora a conta bate com o cabeçalho real, e o piso é o que o painel de fato
     precisa: abaixo de 560px a barra lateral começa a cortar. Onde nem isso
     cabe, numa tela de 768px, nenhum arranjo de CSS resolve e o caminho é o
     botão de tela cheia do app. */
  .viz-embed { height: calc(100vh - 175px); min-height: 600px; display: block; }
  @media (max-width: 992px) { .viz-embed { height: 80vh !important; min-height: 560px; } }
  @media (max-width: 576px) { .viz-embed { height: 85vh !important; min-height: 520px; } }

  /* O h1 do site vai até 8rem, o que faz sentido numa capa e não numa página
     cujo conteúdo é um painel. Só aqui, menor. Economiza ~110px de cabeçalho,
     que vão todos para o quadro. */
  .title-about { font-size: clamp(2rem, 2.2vw + 0.9rem, 3.1rem) !important; }
  .viz-intro {
    font-size: clamp(1rem, 0.5vw + 0.85rem, 1.15rem) !important;
    max-width: 820px; margin: 14px auto 0 !important; line-height: 1.5;
  }
</style>

<br><br>
