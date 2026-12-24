within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
model Crossflow "Cross flow | Single pass, both streams unmixed or one mixed"
  extends PartialMethod;
  parameter Boolean C_max_mixed=false "= true if the stream with the larger heat capacity rate is mixed";
  parameter Boolean C_min_mixed=false "= true if the stream with the smaller heat capacity rate is mixed";
  // Internal calculation for manual checking if actual and specified C_min/max are as expected
protected
  Integer C_min_stream=if abs(C_min - C_1) <= 100*Modelica.Constants.eps then 1
       else 2;
  Integer C_max_stream=if abs(C_max - C_1) <= 100*Modelica.Constants.eps then 1
       else 2;
  SItf.NonDim C_r_lim=max(C_r, 1e-6) "C_r, kept off zero, where the formulas divide by it; they are at their limit there";
equation
  if epsilonMethod then
    if not C_max_mixed and not C_min_mixed then
      method = 1 - exp(1/C_r_lim*NTU^0.22*(exp(-C_r_lim*NTU^0.78) - 1));
    elseif C_max_mixed and not C_min_mixed then
      method = 1/C_r_lim*(1 - exp(-C_r_lim*(1 - exp(-NTU))));
    elseif not C_max_mixed and C_min_mixed then
      method = 1 - exp(-1/C_r_lim*(1 - exp(-C_r_lim*NTU)));
    else
      assert(false, "Both streams mixed is not supported: set C_max_mixed or C_min_mixed to false.");
      method = 0;
    end if;
  else
    if C_max_mixed and not C_min_mixed then
      method = -log(1 + 1/C_r_lim*log(1 - epsilon*C_r_lim));
    elseif not C_max_mixed and C_min_mixed then
      method = -1/C_r_lim*log(C_r_lim*log(1 - epsilon) + 1);
    else
      assert(C_max_mixed or C_min_mixed, "Both streams unmixed has no formula for NTU: set epsilonMethod = true.");
      assert(not (C_max_mixed and C_min_mixed), "Both streams mixed is not supported: set C_max_mixed or C_min_mixed to false.");
      method = 0;
    end if;
  end if;
  annotation (defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Effectiveness-NTU relations of a single pass cross flow exchanger [Incropera2007, Tables 11.3 and 11.4, pp. 689-690], for both streams unmixed or one of them mixed.</p>
<h4>Use</h4>
<ul>
<li>Both streams unmixed has only the formula for the effectiveness. Keep <code>epsilonMethod = true</code> there, also when the effectiveness is given.</li>
<li>For a fluid that boils or condenses, <code>C_r</code> may be zero.</li>
</ul>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
</html>"));
end Crossflow;
