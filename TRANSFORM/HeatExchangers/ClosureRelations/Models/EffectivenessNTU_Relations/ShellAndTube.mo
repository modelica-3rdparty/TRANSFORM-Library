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
  assert(n < 1.5 or not reversed, "One stream flows against its design direction: several shell passes have no relation for this, so that of the design direction is used.",
    AssertionLevel.warning);
  if epsilonMethod then
    // The formula of the page times 1 - exp(-NTU_1*S), so that NTU = 0 does not divide by zero.
    epsilon_1 = 2*(1 - exp(-NTU_1*sqrt(1 + C_r^2)))/((1 + C_r)*(1 - exp(-NTU_1*sqrt(1 +
      C_r^2))) + sqrt(1 + C_r^2)*(1 + exp(-NTU_1*sqrt(1 + C_r^2))));
    // The formula of the page times (1 - epsilon_1)^n, so that epsilon_1 = 1 (C_r = 0, large NTU) does not divide by zero.
    // C_r = 1, also up to rounding, gives 0/0 in the general formula; the other branch is its limit.
    method = noEvent(if C_r < 1 - 1e-6 then ((1 - epsilon_1*C_r)^n - (1 - epsilon_1)^n)
      /((1 - epsilon_1*C_r)^n - C_r*(1 - epsilon_1)^n) else n*epsilon_1/(1 + (n -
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
<h4>Equations</h4>
<p>One shell pass, with <code>S = sqrt(1 + C_r^2)</code> and <code>NTU_1 = NTU/n</code>:</p>
<pre>
epsilon_1 = 2/(1 + C_r + S*(1 + exp(-NTU_1*S))/(1 - exp(-NTU_1*S)))
</pre>
<p><code>n</code> shell passes, with <code>F = (1 - epsilon_1*C_r)/(1 - epsilon_1)</code>:</p>
<pre>
epsilon = (F^n - 1)/(F^n - C_r)                      C_r &lt; 1
epsilon = n*epsilon_1/(1 + (n - 1)*epsilon_1)        C_r = 1
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Each shell pass has an even number of tube passes, and the shell passes are in counter flow with each other.</li>
<li>One shell pass can not reach every effectiveness: if <code>epsilon</code> is given, it must be below that of an infinite <code>NTU</code>, <code>2/(1 + C_r + S)</code>.</li>
</ul>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
</html>"));
end ShellAndTube;
