within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model OhmicHeatGeneration "Ohmic heat generation of a current along dimension 1"
  extends PartialInternalHeatGeneration;
  input SI.Current I = 0 "Current through every volume along dimension 1, all parallel components" annotation(Dialog(group="Inputs"));
  input SI.Current Is[nVs[1]] = fill(I,nVs[1]) "Current through each volume, all parallel components, if not uniform" annotation(Dialog(group="Inputs"));
  SI.Resistance R[nVs[1]] "Electrical resistance, all parallel components together";
  SI.Resistivity rho_e[nVs[1]] = Material.electricalResistivity(states) "Electrical resistivity";
equation
  for i in 1:nVs[1] loop
    R[i] = rho_e[i]*lengths_1[i]*2/(crossAreas_1[i] + crossAreas_1[i+1]);
    Q_flows[i] = R[i]*Is[i]^2;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The current flows along dimension 1, from one port to the other, through the faces <code>crossAreas_1</code>. It therefore does not fit a wire that carries current along its axis and is divided along its radius.</p>
</html>"));
end OhmicHeatGeneration;
