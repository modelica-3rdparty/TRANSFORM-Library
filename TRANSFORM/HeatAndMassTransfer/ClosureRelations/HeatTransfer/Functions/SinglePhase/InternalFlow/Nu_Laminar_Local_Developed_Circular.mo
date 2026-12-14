within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_Laminar_Local_Developed_Circular
  "Laminar | Local | Circular pipe"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.Length x "Distance from the start of heat transfer";
  input SI.Length dimension
    "Pipe diameter";
  input Boolean constantTwall=true
    "= true for constant wall temperature, false constant heat flux";
  output SI.NusseltNumber Nu "Nusselt number";
protected
  Real Nu_T1=3.66 "S1:Eq. G1-1";
  Real Nu_T2 "S1:Eq. G1-2";
  Real Nu_H1=4.354 "S1:Eq. G1-14";
  Real Nu_H2 "S1:Eq. G1-15";
  SI.NusseltNumber Nu_T
    "Constant wall temperature Nusselt number - S1:Eq. G1-3";
  SI.NusseltNumber Nu_H
    "Constant heat flux Nusselt number  - S1:Eq. G1-16";
algorithm
  Nu_T2 := 1.077*(Re*Pr*dimension/x)^(1/3);
  Nu_T := (Nu_T1^3 + 0.7^3 + (Nu_T2 - 0.7)^3)^(1/3);
  Nu_H2 := 1.302*(Re*Pr*dimension/x)^(1/3);
  Nu_H := (Nu_H1^3 + 1 + (Nu_H2 - 1)^3)^(1/3);
  if constantTwall then
    Nu := Nu_T;
  else
    Nu := Nu_H;
  end if;
  annotation (Documentation(info="<html>
<p>Local Nusselt number of laminar flow in a round pipe [VDI2010], for Reynolds numbers up to about 2300 and Prandtl numbers of 0.1 to 1000.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>x</code> is the distance from the point where heating or cooling starts. The velocity profile is developed there and the temperature profile is not: the value is highest near <code>x = 0</code>, which itself divides by zero, and falls to 3.66 or 4.35.</li>
<li>For round pipes only: a hydraulic diameter does not correct for the shape in laminar flow. Far from the inlet, the value between parallel plates is 7.54 instead of 3.66 [Lienhard2024, p. 387]. For rectangular ducts, use <code>Nu_Laminar_Local_Developed_Rectangular</code>.</li>
</ul>
<h4>References</h4>
<p>[VDI2010] <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[Lienhard2024] Lienhard, J. H. V and Lienhard, J. H. IV. <i>A Heat Transfer Textbook</i>, 6th edition. Phlogiston Press, 2024. https://ahtt.mit.edu</p>
</html>"));
end Nu_Laminar_Local_Developed_Circular;
