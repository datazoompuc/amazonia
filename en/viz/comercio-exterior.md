---
layout: default
title: Foreign Trade
lang: en
description: "Foreign trade in the Legal Amazon: export value and quantity by municipality, product and destination country"
---

<link rel="stylesheet" href="style.css">

<h1 class="title-about">Foreign Trade</h1>

<p class="text-center viz-intro">
  Explore the Legal Amazon's exports from 1997 to today: municipality ranking,
  composition by product category, year-over-year change, trends, free comparison
  and a map. Switch between <strong>value</strong> in dollars and
  <strong>quantity</strong> in kilos, and break the data down by municipality,
  product or destination country.
</p>

<!-- The static app, served by GitHub Pages from the datazoom_viz repository.
       ?embed=1 hides what this page already shows: brand, description, logo and the
       language toggle (the nav bar owns language here, reloading the whole page;
       the app's own toggle would switch only the iframe). -->
<div class="container-fluid p-0">
  <iframe
    class="viz-embed"
    src="{{ site.viz_app_base }}/comex_exp_municipio/?lang=en&amp;embed=1"
    width="100%"
    frameborder="0"
    allowfullscreen
    loading="lazy"
    title="Foreign trade in the Legal Amazon — Data Zoom"
  ></iframe>
</div>

<br>
<br>

<div class="container my-4">
  <div class="row">
    <div class="col-md-3" style="text-align:left;">
      <h2 style="font-size:20px;line-height:1.5">
        INFORMATION ABOUT THE DATABASE USED IN THIS VISUALIZATION
      </h2><br><br><br>
    </div>
    <div class="col-md-9">
     <div class="rodape_viz">
      <p>
        Data collected and treated by <a href="https://www.gov.br/mdic/pt-br/assuntos/comercio-exterior/estatisticas/base-de-dados-bruta/" target="_blank" rel="noreferrer noopener">Comex Stat</a>.
        The Comex data set gathers data extracted from Siscomex (Integrated Foreign Trade System), which is a database
        containing information on all products imported or exported from Brazil.
      </p>

      <p>
        <strong>Want the data behind this chart?</strong> It comes from our
        <strong>datazoom.amazonia</strong> package, in <strong>R</strong>. In your console:
      </p>
      <pre class="dzam-code"><code>install.packages("datazoom.amazonia")

data &lt;- datazoom.amazonia::load_br_trade(
  dataset     = "export_mun",
  time_period = 1997:2026
)</code></pre>
      <p>
        The same package gives you the other Legal Amazon datasets behind our visualizations.
        The full list, with examples, is in
        <a href="{{ site.baseurl }}/en/codigos-e-dados/">Codes and Data</a>; the package source
        is on <a href="https://github.com/datazoompuc/datazoom.amazonia" target="_blank" rel="noreferrer noopener">GitHub</a>.
      </p>
     <br>
      <p style="background:#f0f0f0;border:1px solid #dbdbdb;border-radius:6px; padding:15px 15px 15px 30px; text-align: justify;">
        <strong>Attention</strong>: This visualization is fed by data processed through the
        <code class="code_viz">datazoom.amazonia</code> package in <code class="code_viz">R</code>
        (<code class="code_viz">load_br_trade()</code> function) and is subject to error due to changes in external sources.
        The most recent year may be incomplete, in which case the app labels how many months have been published so far.
        If the user identifies any discrepancy in information, we request that you report it in
        <a href="https://github.com/datazoompuc/datazoom.amazonia/issues" target="_blank" rel="noreferrer noopener">GitHub Issues</a>.
      </p>
     </div>
   </div>
  </div>
</div>

<!-- The app is a dashboard with a sidebar: it needs height, not the 800px band
     the older visualizations used. vh to fill the screen, with a floor for short ones. -->
<style>
  /* same code block used in Codes and Data */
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
