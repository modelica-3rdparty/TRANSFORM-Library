within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
model Nus_McCartyWolf_Simple
  "McCarthy-Wolf | Simple | A*Re^B*Pr^C*(Tw/Tb)^D"
  extends PartialSinglePhase;
  input Real A0=0.025 "Multiplication value" annotation (Dialog(group="Inputs"));
  input Real As0[nHT,nSurfaces]=fill(
      A0,
      nHT,
      nSurfaces) "Multiplication value per segment and surface, if non-uniform" annotation (Dialog(group="Inputs"));
  input Real B0=0.8 "Exponent to Reynolds number"
    annotation (Dialog(group="Inputs"));
  input Real Bs0[nHT,nSurfaces]=fill(
      B0,
      nHT,
      nSurfaces) "Exponent to Reynolds number per segment and surface, if non-uniform" annotation (Dialog(group="Inputs"));
  input Real C0=0.4 "Exponent to Prandtl number"
    annotation (Dialog(group="Inputs"));
  input Real Cs0[nHT,nSurfaces]=fill(
      C0,
      nHT,
      nSurfaces) "Exponent to Prandtl number per segment and surface, if non-uniform" annotation (Dialog(group="Inputs"));
  input Real D0=-0.55 "Exponent to wall-to-bulk temperature ratio"
    annotation (Dialog(group="Inputs"));
  input Real Ds0[nHT,nSurfaces]=fill(
      D0,
      nHT,
      nSurfaces) "Exponent to temperature ratio per segment and surface, if non-uniform" annotation (Dialog(group="Inputs"));
  input SI.Length[nHT,nSurfaces] L_char=transpose({dimensions for i in 1:
      nSurfaces}) "Characteristic dimension for calculation of alpha"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductivity[nHT,nSurfaces] lambda=transpose({mediaProps.lambda
      for i in 1:nSurfaces}) "Thermal conductivity for calculation of alpha"
    annotation (Dialog(group="Inputs"));
  input SI.Temperature[nHT, nSurfaces] T_bulk=transpose({mediaProps.T
      for i in 1:nSurfaces}) "Bulk temperature"
    annotation (Dialog(group="Inputs"));
equation
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      Nus[i, j] = As0[i, j]*Res[i]^Bs0[i, j]*Prs[i]^Cs0[i, j]*(Ts_wall[i, j]/T_bulk[i, j])^Ds0[i, j];
    end for;
  end for;
  alphas = Nus .* lambda ./ L_char;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>As <code>Nus_DittusBoelter_Simple</code>, with a factor for the ratio of wall to bulk temperature, for gas that is heated strongly. It is not limited to turbulent flow either and gives no heat transfer at zero flow.</p>
<h4>Assumptions and limits</h4>
<p>The experiments were made with hydrogen and helium in smooth heated tubes, at bulk Reynolds numbers from 4000 to 1500000 and temperature ratios from 1.6 to 11.1 [McCarthy1960, abstract].</p>
<h4>References</h4>
<p>[McCarthy1960] McCarthy, J. R. and Wolf, H. <i>The Heat Transfer Characteristics of Gaseous Hydrogen and Helium</i>. Report RR-60-12, 1960. https://www.osti.gov/biblio/4842792</p>
</html>"));
end Nus_McCartyWolf_Simple;
