within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.ExternalFlow;
function Nu_BellDelaware_BaffledShell "Bell-Delaware (VDI) | Baffled shell side | f_G*f_L*f_B*f_P*f_A*Nu_row"
  extends TRANSFORM.Icons.Function;
  import Modelica.Constants.pi;
  import Modelica.Math.exp;
  input TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  input SI.ReynoldsNumber Re "Reynolds number, m_flow*l/(D_i*S*mu) with l = pi/2*d_o";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.PrandtlNumber Pr_w "Prandtl number at the wall temperature";
  output SI.NusseltNumber Nu "Nusselt number alpha*l/lambda with l = pi/2*d_o, average of all tubes";
protected
  Real a = shell.s1/shell.d_o "Pitch ratio across the flow";
  Real b = shell.s2/shell.d_o "Pitch ratio along the flow";
  Real psi = if b >= 1 then 1 - pi/(4*a) else 1 - pi/(4*a*b) "Void fraction of the bundle";
  SI.Length e = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.gap_TubeRow(shell.toggleStaggered, shell.d_o, shell.s1, shell.s2) "Narrowest gap between tubes";
  SI.Area A_E = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_TubeBundle(shell.S, shell.e1, shell.nes, e) "Cross flow area, at the ends too with the central spacing S";
  Real gamma = 2*Modelica.Math.acos(1 - 2*shell.H/shell.D_l) "Central angle of the baffle cut";
  SI.Area A_GSB "Gap between shell and baffle";
  SI.Area A_GTB "Gaps between baffle and tubes";
  SI.Area A_SG "All gaps of one baffle";
  Real R_G = shell.n_W/shell.n_T "Share of the tubes in the windows";
  Real R_B = shell.S*max(0, shell.D_i - shell.DB - e)/A_E "Bypass over cross flow area";
  Real R_S "Sealing strips per tube row";
  Real k_B "Bypass, less the effect of the sealing strips";
  Real f_A "Arrangement of the tubes";
  Real f_G "Window";
  Real f_L "Leakage";
  Real f_B "Bypass";
  Real f_P "Properties at the wall";
  SI.ReynoldsNumber Re_psi "Reynolds number in the void of the bundle";
  SI.NusseltNumber Nu_lam "Laminar part";
  SI.NusseltNumber Nu_turb "Turbulent part";
algorithm
  // Also checked in BaffledShell_Sizes, but the division comes first
  assert(shell.n_MR > 0, "Baffled shell: nes, n_MR and n_MRE must be larger than 0.");
  R_S := shell.n_s/shell.n_MR;
  (A_SG,A_GSB,A_GTB) := TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.crossArea_BaffleGaps(shell.d_o, shell.d_B, shell.D_i, shell.D_l, gamma, shell.n_T, shell.n_W);
  // Held at about 1 near zero flow, outside the range of the method: the laminar part has an infinite slope at zero
  Re_psi := ((Re/psi)^4 + 1)^0.25;
  Nu_lam := 0.664*sqrt(Re_psi)*Pr^(1/3);
  Nu_turb := 0.037*Re_psi^0.8*Pr/(1 + 2.443*Re_psi^(-0.1)*(Pr^(2/3) - 1));
  f_A := if shell.toggleStaggered then 1 + 2/(3*b) else 1 + 0.7*(b/a - 0.3)/(psi^1.5*(b/a + 0.7)^2);
  f_G := 1 - R_G + 0.524*R_G^0.32;
  f_L := if A_SG < 1e-9*A_E then 1 else 0.4*A_GTB/A_SG + (1 - 0.4*A_GTB/A_SG)*exp(-1.5*A_SG/A_E);
  // R_S = 0 is a case of its own: the derivative of the power is infinite there
  k_B := if R_S <= 0 then R_B elseif R_S < 0.5 then R_B*(1 - (2*R_S)^(1/3)) else 0;
  f_B := exp(-TRANSFORM.Math.spliceTanh(1.35, 1.5, Re_psi - 100, 20)*k_B);
  f_P := (Pr/Pr_w)^(if Pr > Pr_w then 0.25 else 0.11);
  Nu := f_G*f_L*f_B*f_P*f_A*(0.3 + sqrt(Nu_lam^2 + Nu_turb^2));
  annotation (Documentation(info="<html>
<p>Average heat transfer coefficient on the shell side of a shell-and-tube heat exchanger with single-segmental baffles, by the Bell-Delaware method in the form of Gaddis and Gnielinski [Gaddis2010]: the Nusselt number of a tube row in cross flow, corrected for the bundle, the windows, the leakage through the baffle gaps, the bypass around the bundle and the properties at the wall.</p>
<h4>Equations</h4>
<p>Lengths and counts are those of the <code>BaffledShell</code> record; <code>l = pi/2*d_o</code>, <code>a = s1/d_o</code>, <code>b = s2/d_o</code>, and <code>e</code> is the narrowest gap between two tubes [Gaddis2010, pp. 731-741].</p>
<ul>
<li><code>Nu = f_G*f_L*f_B*f_P*f_A*(0.3 + sqrt(Nu_lam^2 + Nu_turb^2))</code></li>
<li><code>Nu_lam = 0.664*Re_psi^0.5*Pr^(1/3)</code>, <code>Nu_turb = 0.037*Re_psi^0.8*Pr/(1 + 2.443*Re_psi^(-0.1)*(Pr^(2/3) - 1))</code></li>
<li><code>Re_psi = Re/psi</code> with <code>psi = 1 - pi/(4*a)</code> for <code>b &gt;= 1</code>, else <code>1 - pi/(4*a*b)</code></li>
<li>Bundle: <code>f_A = 1 + 2/(3*b)</code> (staggered) or <code>1 + 0.7*(b/a - 0.3)/(psi^1.5*(b/a + 0.7)^2)</code> (in-line)</li>
<li>Window: <code>f_G = 1 - R_G + 0.524*R_G^0.32</code>, <code>R_G = n_W/n_T</code></li>
<li>Leakage: <code>f_L = 0.4*A_GTB/A_SG + (1 - 0.4*A_GTB/A_SG)*exp(-1.5*A_SG/A_E)</code>, where <code>A_GTB</code> is the gap area of a baffle to its tubes, <code>A_SG</code> that to the tubes and the shell, and <code>A_E = S*(2*e1 + nes*e)</code></li>
<li>Bypass: <code>f_B = exp(-beta*R_B*(1 - (2*n_s/n_MR)^(1/3)))</code>, at most 1, with <code>R_B = S*(D_i - DB - e)/A_E</code> and <code>beta</code> = 1.5 below <code>Re_psi</code> = 100, 1.35 above</li>
<li>Wall: <code>f_P = (Pr/Pr_w)^0.25</code> for <code>Pr &gt; Pr_w</code>, else <code>(Pr/Pr_w)^0.11</code></li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For liquids in single-phase flow in this range [Gaddis2010, pp. 731-741]:
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td>Quantity</td><td>Range</td></tr>
<tr><td><code>Re_psi</code></td><td>10 to 1e5</td></tr>
<tr><td><code>Pr</code></td><td>3 to 1e3</td></tr>
<tr><td><code>S/D_i</code></td><td>0.2 to 1</td></tr>
<tr><td><code>R_G</code>, <code>A_SG/A_E</code></td><td>at most 0.8</td></tr>
<tr><td><code>R_B</code></td><td>at most 0.5</td></tr>
<tr><td>Tube pitch over <code>d_o</code></td><td>1.2 to 2.2</td></tr>
<tr><td><code>f_G*f_L*f_B</code></td><td>at least 0.3</td></tr>
</table></li>
<li>The baffle spacing <code>S</code> stands for the whole shell, also where the end spacings differ from it.</li>
<li>For a shell of 200 mm with 85 tubes, cooled water and 9 baffles, the method gives 33 to 37 % more than the measured coefficient [Cieslinski2026].</li>
<li>The worked example of the VDI Heat Atlas was not confirmed from the book.</li>
</ul>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[Cieslinski2026] Cieslinski, J. T. et al. <i>Heat Transfer and Pressure Drop in a Shell-and-Tube Heat Exchanger with Segmental Baffles</i>. Energies 19(7), 1760, 2026. https://doi.org/10.3390/en19071760</p>
</html>"));
end Nu_BellDelaware_BaffledShell;
