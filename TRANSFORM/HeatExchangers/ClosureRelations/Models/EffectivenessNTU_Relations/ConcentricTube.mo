within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
model ConcentricTube "Concentric tube | Counter or parallel flow"
  extends PartialMethod;
  parameter Boolean counterflow=false "= true for counter flow, false for parallel flow";
protected
  Boolean counter=not (counterflow == reversed) "= true if the two streams now flow against each other";
equation
  if epsilonMethod then
    if not counter then
      method = (1 - exp(-NTU*(1 + C_r)))/(1 + C_r);
    else
      method = noEvent(if C_r < 1 - 1e-6 then (1 - exp(-NTU*(1 - C_r)))/(1 - C_r*exp(-
        NTU*(1 - C_r))) else NTU/(1 + NTU));
    end if;
  else
    if not counter then
      method = -log(1 - epsilon*(1 + C_r))/(1 + C_r);
    else
      method = noEvent(if C_r < 1 - 1e-6 then 1/(C_r - 1)*log((epsilon - 1)/(epsilon*
        C_r - 1)) else epsilon/(1 - epsilon));
    end if;
  end if;
  annotation (defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Effectiveness-NTU relations of a concentric tube exchanger [Incropera2007, Tables 11.3 and 11.4, pp. 689-690].</p>
<h4>References</h4>
<p>[Incropera2007] Incropera, F. P. and DeWitt, D. P. <i>Fundamentals of Heat and Mass Transfer</i>, 6th edition, 2007.</p>
</html>"));
end ConcentricTube;
