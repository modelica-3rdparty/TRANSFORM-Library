within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_LiquidMetal_Developed_Circular
  "Liquid metal | Turbulent, fully developed | Circular tube"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input Boolean constantTwall=true
    "= true for constant wall temperature, false constant heat flux";
  output SI.NusseltNumber Nu "Nusselt number";
protected
  SI.PecletNumber Pe=TRANSFORM.Utilities.CharacteristicNumbers.PecletNumber(Re,
      Pr);
  SI.NusseltNumber Nu_T
    "Constant wall temperature Nusselt number - S1:Eq. 10-2";
  SI.NusseltNumber Nu_H
    "Constant heat flux Nusselt number  - S1:Eq. 10-3";
algorithm
  Nu_T := 7.0 + 0.025*Pe^0.8;
  Nu_H := 5.0 + 0.025*Pe^0.8;
  if constantTwall then
    Nu := Nu_T;
  else
    Nu := Nu_H;
  end if;
  annotation (Documentation(info="<html>
<p>Nusselt number of liquid metal in fully developed turbulent flow in a round tube [ElWakil1993], for constant heat flux (Lyon-Martinelli) or constant wall temperature (Seban-Shimazaki). For liquid metal along rod bundles, use the functions in <code>ExternalFlow.LiquidMetal</code>.</p>
<h4>References</h4>
<p>[ElWakil1993] El-Wakil, M. M. <i>Nuclear Heat Transport</i>. 1993.</p>
</html>"));
end Nu_LiquidMetal_Developed_Circular;
