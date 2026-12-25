within TRANSFORM.Math;
function interpolate2D "Interpolate a 2D data table"
  input Real x[:]
    "x-abscissa table vector (strict monotonically increasing values required)";
  input Real y[:] "y-abscissa table vector (strict monotonically increasing values required)";
  input Real data[size(x,1),size(y,1)] "Ordinate data table with size(x) rows and size(y) columns";
  input Real xi "Desired x-abscissa value";
  input Real yi "Desired y-abscissa value";
  input Boolean useBound = false "= true then value outside bounds are constant";
  output Real val "Ordinate value corresponding to (xi,yi)";
output Real[size(x,1)] temp;
protected
    Integer N = size(x,1);
    Real data_red[N] "Reduced data set after first interpolation";
algorithm
  for i in 1:N loop
  data_red[i] :=TRANSFORM.Math.interpolate_wLimit(
      y,
      data[i, :],
      yi,
      1,
      useBound);
  end for;
  temp :=data_red;
  val :=TRANSFORM.Math.interpolate_wLimit(
    x,
    data_red,
    xi,
    1,
    useBound);
  annotation (Documentation(info="<html>
<p>Linear interpolation in a table of two variables, first along <code>y</code> in every row, then along <code>x</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Outside the table the result goes on along the straight line of the last interval. With <code>useBound = true</code> it keeps the value at the edge.</li>
<li>The second output, <code>temp</code>, holds the values at <code>yi</code> for each <code>x</code> of the table.</li>
</ul>
</html>"));
end interpolate2D;
