within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
model ShellAndTube "Shell and tube | n shell passes"
  extends PartialMethod;
  parameter Real n=1 "# of shell passes";
protected
  SItf.NonDim E;
  SItf.NonDim epsilon_1;
  SItf.NonDim F;
  SItf.NonDim NTU_1;
equation
  if epsilonMethod then
    epsilon_1 = 2/(1 + C_r + sqrt(1 + C_r^2)*(1 + exp(-NTU_1*sqrt(1 + C_r^2)))/(
      1 - exp(-NTU_1*sqrt(1 + C_r^2))));
    // C_r = 1, also up to rounding, gives 0/0 in the general formula; the other branch is its limit.
    method = noEvent(if C_r < 1 - 1e-6 then (((1 - epsilon_1*C_r)/(1 - epsilon_1))^n - 1)
      /(((1 - epsilon_1*C_r)/(1 - epsilon_1))^n - C_r) else n*epsilon_1/(1 + (n -
      1)*epsilon_1));
    E = 0;
    F = 0;
    NTU_1 = NTU/n;
  else
    E = (2/epsilon_1 - (1 + C_r))/sqrt(1 + C_r^2);
    epsilon_1 = noEvent(if C_r < 1 - 1e-6 then (F - 1)/(F - C_r) else epsilon/(n - (n -
      1)*epsilon));
    F = ((epsilon*C_r - 1)/(epsilon - 1))^(1/n);
    NTU_1 = -1/sqrt((1 + C_r^2))*log((E - 1)/(E + 1));
    method = n*NTU_1;
  end if;
  annotation (defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Effectiveness-NTU relations of a shell and tube exchanger [Incropera2007, Tables 11.3 and 11.4, pp. 689-690] with <code>n</code> equal shell passes in series. <code>NTU</code> is that of all shell passes together.</p>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
</html>"));
end ShellAndTube;
