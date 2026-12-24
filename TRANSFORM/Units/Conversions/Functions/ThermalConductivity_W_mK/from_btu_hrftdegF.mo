within TRANSFORM.Units.Conversions.Functions.ThermalConductivity_W_mK;
function from_btu_hrftdegF
  "Thermal Conductivity: [btu(IT)/(hr*ft*F)] -> [W/(m*K)]"
  extends BaseClasses.from;
algorithm
  y := u*1.7307346663714;
  annotation (Documentation(info="<html>
<p>Converts a thermal conductivity from Btu/(h.ft.degF) to W/(m.K): <code>y = u*1.7307346663714</code>. The Btu is that of the International Table, 1055.05585262 J.</p>
</html>"));
end from_btu_hrftdegF;
