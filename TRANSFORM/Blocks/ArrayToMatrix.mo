within TRANSFORM.Blocks;
block ArrayToMatrix "Arranges a vector as a matrix, row by row"
  parameter Integer n=1 "# of elements of u, nrows*ncolumns";
  parameter Integer nrows=1 "# of rows of y";
  parameter Integer ncolumns=1 "# of columns of y";
  Modelica.Blocks.Interfaces.RealInput u[n] "Vector, first row of the matrix first" annotation (Placement(
        transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput y[nrows,ncolumns] "Matrix"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));

equation
  for ii in 1:nrows loop
    for jj in 1:ncolumns loop
      y[ii, jj] = u[ncolumns*(ii - 1) + jj];
    end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false),
        graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-100,20},{100,-20}},
          textColor={28,108,200},
          textString="[] -> [ , ]")}), Diagram(coordinateSystem(
          preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Arranges the elements of a vector as a matrix, one row after the other.</p>
<h4>Equations</h4>
<pre>y[i,j] = u[(i - 1)*ncolumns + j]</pre>
<h4>Use</h4>
<ul>
<li>Set <code>n</code>, <code>nrows</code> and <code>ncolumns</code> together, with <code>n = nrows*ncolumns</code>. Elements of a longer vector are left out without a message.</li>
</ul>
</html>"));
end ArrayToMatrix;
