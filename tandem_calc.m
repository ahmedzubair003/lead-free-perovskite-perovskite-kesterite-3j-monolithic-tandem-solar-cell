file_dirc = "C:\Dummy\Path";

subcell_files = {...
    file_dirc + "\top_cell.mat", ...
    file_dirc + "\bottom_cell.mat"}; % Add more files as needed

num_cells = length(subcell_files);
V_cells = cell(1, num_cells);
J_cells = cell(1, num_cells);

for k = 1:num_cells
    load(subcell_files{k}, 'V', 'J', 'P');
    V_cells{k} = V;
    J_cells{k} = -J;
end

J_min = min(cellfun(@(x) max(x), J_cells));
J_tandem = linspace(0, J_min, 100);

V_tandem = zeros(size(J_tandem));
for k = 1:num_cells
    V_tandem = V_tandem + interp1(J_cells{k}, V_cells{k}, J_tandem, 'pchip', 'extrap');
end

J_max = max(J_tandem);
V_extrap = [0; V_tandem'];
J_extrap = [J_max; J_tandem'];

V_dense = linspace(min(V_extrap), max(V_extrap), 200);
J_dense = interp1(V_extrap, J_extrap, V_dense, 'pchip');
J_dense(J_dense < 0) = 0;

P_tandem = J_dense .* V_dense;
[Pmax, idx_max] = max(P_tandem);
V_mpp = V_dense(idx_max);
Voc = max(V_dense);
Jsc = max(J_dense);
FF = (Pmax / (Voc * Jsc)) * 100;
eta = (Pmax / 100) * 100;

disp('Performance Metrics:');
disp(['Eta (%) = ', num2str(eta)]);
disp(['Jsc (mA/cm^2) = ', num2str(Jsc)]);
disp(['Voc (V) = ', num2str(Voc)]);
disp(['FF (%) = ', num2str(FF)]);
disp(['Pmax = ', num2str(Pmax)]);
disp(['V at MPP = ', num2str(V_mpp)]);
