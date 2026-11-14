# Interactive risk-of-bias summary bar chart

Wraps
[`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md)
in [`plotly::ggplotly()`](https://rdrr.io/pkg/plotly/man/ggplotly.html)
to produce an interactive version with hover tooltips and zoom. Requires
the plotly package.

## Usage

``` r
rob_summary_interactive(data, tool = "ROB2", ...)
```

## Arguments

- data:

  A data frame of risk-of-bias assessments (see
  [`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md)).

- tool:

  Character. Assessment tool name (see
  [`rob_tools`](https://abuawwadmhmd-art.github.io/robview/reference/rob_tools.md)).

- ...:

  Additional arguments passed to
  [`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md).

## Value

A `plotly` object.

## Examples

``` r
if (requireNamespace("plotly", quietly = TRUE)) {
  rob_summary_interactive(data_rob2, tool = "ROB2", quiet = TRUE)
}

{"x":{"data":[{"orientation":"v","width":[72.599999999999994,58.899999999999999,81.299999999999997,77.299999999999997,73.099999999999994],"base":[4.6500000000000004,3.6499999999999999,2.6499999999999999,1.6499999999999999,0.65000000000000002],"x":[63.700000000000003,70.549999999999997,59.350000000000001,61.350000000000001,63.450000000000003],"y":[0.69999999999999929,0.69999999999999973,0.70000000000000018,0.70000000000000018,0.70000000000000007],"text":["Pct: 72.6<br />Domain: D1<br />Judgement: Low","Pct: 58.9<br />Domain: D2<br />Judgement: Low","Pct: 81.3<br />Domain: D3<br />Judgement: Low","Pct: 77.3<br />Domain: D4<br />Judgement: Low","Pct: 73.1<br />Domain: D5<br />Judgement: Low"],"type":"bar","textposition":"none","marker":{"autocolorscale":false,"color":"rgba(2,166,150,1)","line":{"width":1.1338582677165354,"color":"rgba(255,255,255,1)"}},"name":"Low","legendgroup":"Low","showlegend":true,"xaxis":"x","yaxis":"y","hoverinfo":"text","frame":null},{"orientation":"v","width":[20.200000000000003,33.899999999999999,11.500000000000002,22.700000000000003,19.699999999999996],"base":[4.6500000000000004,3.6499999999999999,2.6499999999999999,1.6499999999999999,0.65000000000000002],"x":[17.300000000000004,24.150000000000002,12.950000000000003,11.350000000000001,17.050000000000001],"y":[0.69999999999999929,0.69999999999999973,0.70000000000000018,0.70000000000000018,0.70000000000000007],"text":["Pct: 20.2<br />Domain: D1<br />Judgement: Some concerns","Pct: 33.9<br />Domain: D2<br />Judgement: Some concerns","Pct: 11.5<br />Domain: D3<br />Judgement: Some concerns","Pct: 22.7<br />Domain: D4<br />Judgement: Some concerns","Pct: 19.7<br />Domain: D5<br />Judgement: Some concerns"],"type":"bar","textposition":"none","marker":{"autocolorscale":false,"color":"rgba(226,223,7,1)","line":{"width":1.1338582677165354,"color":"rgba(255,255,255,1)"}},"name":"Some concerns","legendgroup":"Some concerns","showlegend":true,"xaxis":"x","yaxis":"y","hoverinfo":"text","frame":null},{"orientation":"v","width":[7.2000000000000011,7.2000000000000011,7.2000000000000011,7.2000000000000011],"base":[4.6500000000000004,3.6499999999999999,2.6499999999999999,0.65000000000000002],"x":[3.6000000000000005,3.6000000000000005,3.6000000000000005,3.6000000000000005],"y":[0.69999999999999929,0.69999999999999973,0.70000000000000018,0.70000000000000007],"text":["Pct:  7.2<br />Domain: D1<br />Judgement: High","Pct:  7.2<br />Domain: D2<br />Judgement: High","Pct:  7.2<br />Domain: D3<br />Judgement: High","Pct:  7.2<br />Domain: D5<br />Judgement: High"],"type":"bar","textposition":"none","marker":{"autocolorscale":false,"color":"rgba(214,28,39,1)","line":{"width":1.1338582677165354,"color":"rgba(255,255,255,1)"}},"name":"High","legendgroup":"High","showlegend":true,"xaxis":"x","yaxis":"y","hoverinfo":"text","frame":null}],"layout":{"margin":{"t":23.970112079701121,"r":15.940224159402243,"b":37.924449979244507,"l":23.578248235782485},"paper_bgcolor":"rgba(255,255,255,1)","font":{"color":"rgba(0,0,0,1)","family":"","size":14.611872146118724},"xaxis":{"domain":[0,1],"automargin":true,"type":"linear","autorange":false,"range":[0,102],"tickmode":"array","ticktext":["0%","25%","50%","75%","100%"],"tickvals":[0,25,50,75,100],"categoryorder":"array","categoryarray":["0%","25%","50%","75%","100%"],"nticks":null,"ticks":"","tickcolor":null,"ticklen":3.6529680365296811,"tickwidth":0,"showticklabels":true,"tickfont":{"color":"rgba(77,77,77,1)","family":"","size":11.68949771689498},"tickangle":-0,"showline":false,"linecolor":null,"linewidth":0,"showgrid":true,"gridcolor":"rgba(235,235,235,1)","gridwidth":0.66417600664176002,"zeroline":false,"anchor":"y","title":{"text":"Studies (%)","font":{"color":"rgba(0,0,0,1)","family":"","size":14.611872146118724}},"hoverformat":".2f"},"yaxis":{"domain":[0,1],"automargin":true,"type":"linear","autorange":false,"range":[0.40000000000000002,5.5999999999999996],"tickmode":"array","ticktext":["D5","D4","D3","D2","D1"],"tickvals":[1,2,3,4,5],"categoryorder":"array","categoryarray":["D5","D4","D3","D2","D1"],"nticks":null,"ticks":"","tickcolor":null,"ticklen":3.6529680365296811,"tickwidth":0,"showticklabels":true,"tickfont":{"color":"rgba(77,77,77,1)","family":"","size":11.955168119551683},"tickangle":-0,"showline":false,"linecolor":null,"linewidth":0,"showgrid":false,"gridcolor":null,"gridwidth":0,"zeroline":false,"anchor":"x","title":{"text":"","font":{"color":"rgba(0,0,0,1)","family":"","size":14.611872146118724}},"hoverformat":".2f"},"shapes":[],"showlegend":true,"legend":{"bgcolor":null,"bordercolor":null,"borderwidth":0,"font":{"color":"rgba(0,0,0,1)","family":"","size":11.68949771689498},"orientation":"h","x":0.5,"y":-0.20000000000000001,"xanchor":"center","yanchor":"top","title":{"text":"Judgement","font":{"color":"rgba(0,0,0,1)","family":"","size":14.611872146118724}}},"hovermode":"closest","barmode":"relative"},"config":{"doubleClick":"reset","modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"source":"A","attrs":{"75f4504d2eeb":{"x":{},"y":{},"fill":{},"type":"bar"}},"cur_data":"75f4504d2eeb","visdat":{"75f4504d2eeb":["function (y) ","x"]},"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
