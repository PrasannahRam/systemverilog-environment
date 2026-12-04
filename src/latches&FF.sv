//latch
always_latch
  if (en) y <= x;

// flip flip / register
always_ff @(posedge clk)
  y <= x;

// register with active low, async reset
always_ff @(posedge clk or negedge rstn)
  if (!rstn) y <= '0;
  else y <= x;

// register with active high, sync reset
always_ff @(posedge clk)
  if (rst) y <= '0;
  else y <= x;

// register with clock enable
always_ff @(posedge clk or negedge rstn)
  if (!rstn)   y <= '0;
  else if (en) y <= x;
