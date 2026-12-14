within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_McCarthyWolf
  "McCarthy-Wolf | Turbulent | A*B*Re^alpha*Pr^beta*(T_b/T_w)^gamma"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Real TemperatureRatio "Ratio of bulk to wall temperature, both in kelvin";
  input Real A = 0.025 "Multiplication value";
  input Real B = 1.06 "Entrance effect factor";
  input Real alpha = 0.8 "Exponent to Reynolds number";
  input Real beta = 0.4 "Exponent to Prandtl number";
  input Real gamma = 0.55 "Exponent to temperature ratio";
  output SI.NusseltNumber Nu "Nusselt number";
algorithm
  Nu := A*B*Re^alpha*Pr^beta*TemperatureRatio^gamma;
  annotation (Documentation(info="<html>
<p>Nusselt number of turbulent gas flow in a tube whose wall is much hotter than the gas [McCarthy1960]. The form is equation 12 of the report WANL-TME-2697.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The effect of the inlet is the constant factor <code>B</code>. The default 1.06 is its value 10 diameters from the inlet and is used at every distance.</li>
</ul>
<h4>References</h4>
<p>[McCarthy1960] McCarthy, J. R. and Wolf, H. <i>The Heat Transfer Characteristics of Gaseous Hydrogen and Helium</i>. Report RR-60-12, 1960. https://www.osti.gov/biblio/4842792</p>
</html>"));
end Nu_McCarthyWolf;
