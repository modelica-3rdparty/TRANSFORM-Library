within TRANSFORM.Math;
function meanFactor
  "Share of each variable area that lies in each fixed area, to average over the fixed areas"
  extends TRANSFORM.Icons.Function;
  input Real[:] variable "Variable areas in order, same total as fixed";
  input Real[:] fixed "Fixed areas in order, same total as variable";
  output Real[size(variable,1), size(fixed,1)] fA "fA[i,j] = part of variable[i] that lies in fixed[j], 0 to 1";
  output Real[size(variable,1), size(fixed,1)] f "f[i,j] = part of fixed[j] that lies in variable[i], 0 to 1";
protected
  Integer nVar=size(variable,1) "Size of variable array";
  Integer nFixed=size(fixed,1) "Size of fixed array";
  Real Asum "Summation of fixed values within variable value";
  Real[nVar,nFixed] f_int=TRANSFORM.Math.variableFactor(variable,fixed);
algorithm
  for i in 1:nVar loop
    Asum :=0;
    for j in 1:nFixed loop
      Asum :=Asum + f_int[i, j]*fixed[j];
    end for;
    for j in 1:nFixed loop
      if Asum < Modelica.Constants.eps then
        fA[i,j] :=0;
      else
        fA[i,j] :=f_int[i, j]*fixed[j]/Asum;
      end if;
    end for;
  end for;
  f :=f_int;
  annotation (Documentation(info="<html>
<p>Compares two divisions of the same area, as <a href=\"modelica://TRANSFORM.Math.variableFactor\">variableFactor</a> does, which also gives <code>f</code>. <code>fA[i,j]</code> is the overlap of <code>variable[i]</code> and <code>fixed[j]</code>, divided by <code>variable[i]</code>. Each row adds up to 1, so it gives the mean temperature of a variable area:</p>
<p><code>T_variable[i] = fA[i,:]*T_fixed</code></p>
<p>The same factors share the heat of the variable areas out to the fixed ones: <code>Q_flows_fixed[j] = -fA[:,j]*Q_flows_variable</code>. The row of a variable area of size 0 is 0.</p>
</html>"));
end meanFactor;
