clc;
close all;
clear;

filename = 'C:\Users\Nathan\Downloads\MFC_DataLog_Average2.csv';
opts = detectImportOptions(filename);
opts.VariableNamingRule = 'preserve';
data = readtable(filename, opts);

% Column indices and names
dataColumns = [53, 56, 58, 59, 60]; 
dataNames = {'N_2O', 'NH_3', 'NO', 'NO_2', 'NOx'};

% Extract RunNumber and phi
RunNumber = data{:,1};  % numeric
phiData = data{:,8};
dilutionRatio = 18;

% Split into Pre (even) and Post (odd) runs
Pre = data(mod(RunNumber,2)==0, :);
Post = data(mod(RunNumber,2)~=0, :);

% Number of gases
nGases = length(dataColumns);

%% --- 1: Species Concentration Plots ---
figure('Name','Species Concentrations','Position',[100 100 1200 600]);
tiledlayout(2,3);

for i = 1:nGases
    nexttile;
    hold on;
    
    % Extract data
    xPre = Pre{:,8};
    yPre = Pre{:,dataColumns(i)} * dilutionRatio;
    xPost = Post{:,8};
    yPost = Post{:,dataColumns(i)} * dilutionRatio;
    
    % Flip pre/post for NH3 visualization
    if strcmp(dataNames{i}, 'NH_3')
        tempX = xPre; tempY = yPre;
        xPre = xPost; yPre = yPost;
        xPost = tempX; yPost = tempY;
    end
    
    scatter(xPre, yPre, 35, 'o', 'filled');
    scatter(xPost, yPost, 35, 's', 'filled');
    %xline(0.95)
    %xline(0.98)
    xlabel('\phi [-]');
    ylabel([dataNames{i} ' [ppm]']);
    title(dataNames{i}, 'Interpreter', 'none');
    legend('Pre Catalyst','Post Catalyst', 'Location','best');
    grid on;
    hold off;
end

%% --- 2: Conversion Efficiency Plot (Separate Figure) ---
figure('Name','Catalyst Conversion Efficiency','Position',[100 100 1000 600]);
hold on;

markers = {'o','s','^','d','v'};

% --- Define signed compression function ---
compressY = @(y) (y >= 0).*y + (y < 0).*(-log10(abs(y)/100 + 1)*100);

for i = 1:nGases
    x = Pre{:,8};
    preVals = Pre{:,dataColumns(i)} * dilutionRatio;
    postVals = Post{:,dataColumns(i)} * dilutionRatio;
    
    % Compute efficiency (signed)
    if strcmp(dataNames{i}, 'NH_3')
        eff = (postVals - preVals) ./ max(preVals, 1e-6) * 100; % slip positive
    else
        eff = (preVals - postVals) ./ max(preVals, 1e-6) * 100;
    end
    eff = min(eff, 100);
    % Apply compression mapping for plotting
    effPlot = compressY(eff);
    
    scatter(x, effPlot, 60, markers{i}, 'filled', 'DisplayName', dataNames{i});
end

% --- Add a horizontal line at y=0 (no label) ---
y0 = compressY(0);
plot(xlim, [y0 y0], 'k--', 'LineWidth', 1.2, 'HandleVisibility','off');

xlabel('\phi [-]');
ylabel('Conversion Efficiency [%]');
title('Catalyst Conversion Efficiency vs. \phi');
legend('Location','bestoutside');
grid on;

% --- Custom tick mapping ---
yTicksReal = [-10 0 20 40 60 80 90 100];
yTicksPlot = compressY(yTicksReal);
set(gca, 'YTick', yTicksPlot, 'YTickLabel', string(yTicksReal));

ylim([min(yTicksPlot) max(yTicksPlot)]);
hold off;
