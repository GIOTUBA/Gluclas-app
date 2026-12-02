% This script provides the smoothed version of the OGTT used in Gluclas 2.0

%%
% close all
clear
clc

%% add download folder to path


name = "DEC 26 V2";           
date = "17_12_2025";          

name_and_date= name + "  " + date;
name_clean = strrep(name, ' ', '_');

date_parts = split(date, '_');           
date_parts = string(date_parts);         

date_for_filename = date_parts(3) + date_parts(2) + date_parts(1);

filename = name_clean + "a_Glucosevalues_" + date_for_filename + ".csv";

base_folder = "D:\MATLAB code for Gluclas 2.0\Real ISO-IV glucose clamps\Smoothing for Gluclas 2.0 (OGTT)\OGTT raw";
filepath = fullfile(base_folder, filename);


data = readmatrix(filepath);
%% time and bg values

% insert time and bg values either manually or with the "readtable" function, be sure that the two vectors are both row vectors
time=[-10 -5 0 10 20 30 40 50 60 70 80 90 120 150 180 210 240]; %   examples, clear, comment or modify them
bg_values=[6.5 7.2 7 8.2 9.4 10 11 11.9 12.7 12.8 13 12.7 10.3 6.7 5.2 4.9 4.4]; %   examples, clear, comment or modify them

%% time and bg values with readmatrix
time=data(:,4);
time=time(~isnan(time))';

bg_values=data(:,5);
bg_values=bg_values(~isnan(bg_values))';


figure
hold on
grid on
scatter(time,bg_values,LineWidth=1.5)
xlabel("Time (min)",FontSize=12)
ylabel("Blood Glucose (mmol/l)",FontSize=12)
xlim([time(1) time(end)])
title(sprintf("OGTT data" + name), 'FontSize', 14)

%% SMOOTHING (NON PARAMETRIC), using "smoothdiscrepancy" function

% parameters you can change
sigma=0.03; % CV of the measurement error, set to 3% for OGTT measurements. Change it only if you are sure that the error in your OGTT measurements has another CV
m=2; % this smoothing technique minimizes the energy of the mth derivative, usually m=2 or m=3. The higher m, the higher the "oscillansions" in the smoothed signal. Start with m=2 and increase it only if you want a more "oscillating" smoothed signal (don't use m=5 or higher)


% from here do not change
time_smoothing=time-time(1);
values_smoothing=bg_values;
t=0:1:time_smoothing(end);
sigma2=sigma^2;
Tv=1;
Tburn=2*time_smoothing(end);
time_burn=time_smoothing+Tburn;
tvBurn=Tv:Tv:time_burn(end);
indin=(Tburn/Tv);
indfin=length(tvBurn);
ys=values_smoothing;
B=diag(ys.^2);


% Here, you can modify the weights assigned to each data point by adjusting
% its uncertainty. The default standard uncertainty for all points is 1.
%
% - If uncertainty > 1, the data point is considered more uncertain and
%   will have less influence on the smoothing process.
% - If uncertainty < 1, the data point is considered more reliable and
%   will have greater influence on the smoothing process.
%
% To modify the uncertainty, update the variable "uncertainty". You can
% also assign different uncertainty values to different data points,
% e.g., uncertainty1 = 0.1, uncertainty2 = 2, etc.
%
% After setting the uncertainty, you need to update the matrix B, which
% contains the squared values of the vector to be smoothed. Specifically,
% modify the diagonal element corresponding to the data point whose
% uncertainty you want to change.
%
% Example: Suppose you want the first two data points (typically t-10 and
% t-5) to have lower uncertainty since the glucose dose for the OGTT has
% not been administered yet. You can set their uncertainty to a value
% smaller than 1 (e.g., uncertainty = 0.1) and update B as follows:
%
%   uncertainty = 0.1;
%   B(1,1) = uncertainty^2 * ys(1)^2;
%   B(2,2) = uncertainty^2 * ys(2)^2;
%
% In general, for the i-th data point with a specific uncertainty_i, update B as:
%
%   B(i,i) = uncertainty_i^2 * ys(i)^2;



[uhat_prot_prov,res,res_rel,gamma,itegramma]=smoothdiscrepancy(time_burn,ys', B, sigma2, tvBurn,m);
rw=res./sqrt(diag(B));
rn=rw/sqrt(sigma2);
tv=tvBurn(indin:indfin)-Tburn;
uhat_prot=uhat_prot_prov(indin:indfin)';
time_smoothing=time_burn-Tburn;


%% PLOT
t_true = t + time(1);

figure

% Smoothing CI
z_alpha = 1.96;
sigma_smoothed = sigma * uhat_prot;
uhat_upper = uhat_prot + z_alpha * sigma_smoothed;
uhat_lower = uhat_prot - z_alpha * sigma_smoothed;
fill_x = [t_true, fliplr(t_true)];
fill_y = [uhat_upper, fliplr(uhat_lower)];

grid on
hold on
scatter(time, bg_values, "r", 'LineWidth', 1.5)
plot(t_true, uhat_prot,"b", 'LineWidth', 1.5)
fill(fill_x, fill_y, 'c', 'FaceAlpha', 0.1)
plot(t_true, uhat_lower, "k--")
plot(t_true, uhat_upper, "k--")

xlim([time(1) time(end)])
% ylim([2.5 13.5])
ylabel('Blood Glucose [mmol/L]', 'FontSize', 12)
xlabel('Time [min]', 'FontSize', 12)
legend("OGTT Sampled", "OGTT Smoothed", 'FontSize', 14)
title(sprintf("OGTT " + name + " smoothed"), 'FontSize', 14)


%% SAVING DATA IN .CSV, uncomment to save

% 
% folderName ='OGTT_smoothed_gluclas'; %change folder
% filename = fullfile(folderName, "OGTT_" + name_and_date + "_smoothed.csv");
% data_to_write = [t_true; uhat_prot];
% writematrix(data_to_write, filename);  % if the file already exists it will be overwritten
% 

% 



