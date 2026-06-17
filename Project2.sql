Create database hr_emp;
use hr_emp;


select * from hr_employee_attrition;

-- 1. Display the first 10 rows from the table.

select * from hr_employee_attrition limit 10;

-- 2 Find the total number of employees in the company. 

select count(employeecount) from hr_employee_attrition;


-- 3. List all unique departments. 

select distinct	(department) from hr_employee_attrition;


-- 4. Show how many employees have left the company and how many are still working. 

select attrition,sum(employeecount) from hr_employee_attrition group by Attrition;

-- 5. Retrieve the list of employees who work overtime. 

select  * from hr_employee_attrition where overtime = "Yes";

-- 6. Find the average monthly income of all employees. 

select avg(monthlyincome) from hr_employee_attrition;

-- 7. Identify employees whose number of companies worked is missing (NULL). 

select * from hr_employee_attrition where NumCompaniesWorked ="0";


-- 8. Find the employee(s) with the maximum monthly income. 

select max(monthlyincome) from hr_employee_attrition limit 1;
-- 9. Count the number of employees by gender. 

select gender,count(employeecount) from hr_employee_attrition group by gender;

-- 10. List all employees who have just joined (YearsAtCompany = 0). 

select * from hr_employee_attrition where YearsAtCompany = "0";

-- 11. Calculate the attrition rate (%) by department. 
select Department ,
count(Attrition) * 100.0 / (select count(Attrition)from Hr_employee_attrition) as Attrition_Percentage 
from hr_employee_attrition 
group by Department;

-- 12. List the top 10 employees with the highest total working years. 

select max(TotalWorkingYears) from hr_employee_attrition group by TotalWorkingYears order by TotalWorkingYears desc limit 10;


-- 13. Group employees into tenure categories (<1yr, 1–3yr, 4–6yr, 7+yr) and count employees in each. 

-- select employeecount from hr_employee_attrition 

-- 14. Find the average monthly income by job level and attrition status. 

select Attrition,joblevel, avg(monthlyincome) from hr_employee_attrition Group by joblevel,Attrition;

-- 15. Identify the top 5 job roles with the highest number of employees who left.

select jobrole ,sum(employeecount),Attrition from hr_employee_attrition where attrition = "Yes" group by jobrole order by sum(employeecount) desc limit 5;
 
-- 16. List employees who left the company within their first year. 

select sum(employeecount),Attrition,TotalWorkingYears from hr_employee_attrition where attrition = "Yes" and TotalWorkingYears = 1  ;

-- 17. Determine the median monthly income of all employees. 

select round(avg(monthlyincome),2) from hr_employee_attrition;

-- 18. Calculate each employee’s approximate new monthly compensation after applying their salary hike percentage. 

select employeecount,Monthlyincome,PercentSalaryHike ,round(monthlyincome * (1 + PercentSalaryHike / 100),2) AS new_monthly_compensation from hr_employee_attrition;

-- 19. Count employees grouped by overtime status and attrition. 

select count(employeecount) as employees,overtime,attrition from hr_employee_attrition group by overtime,attrition;
-- 20. Display the top 10 employees who attended the most training sessions last year. 

select count(employeecount),TrainingTimesLastYear from hr_Employee_attrition Where TrainingTimesLastYear= 1 group by TrainingTimesLastYear;

-- 21. Rank employees by total working years (most experienced = rank 1)

select employeecount,totalworkingyears,
dense_rank() over(order by totalworkingyears desc) as experienced
from hr_employee_attrition;

-- 22. For each department, find employees whose monthly income is in the top 25% of that department. 

select *
from(
select department,monthlyincome,
round(percent_rank() over(partition by department order by monthlyincome),2) as top25
from hr_employee_attrition
) hr_employee_attrition
where top25 >= 0.75;

-- 23. Divide employees into 10 income deciles and find attrition rate for each decile. 

select ntile(10) OVER (ORDER BY MonthlyIncome) AS income_decile,Attrition
from hr_employee_attrition;


select income_decile,count(*) as total_emp,
round(100.0*sum(case when attrition='Yes' then 1 else 0 end)/count(*),2) as attrition_rate
from(
select attrition,
ntile(10) over(order by monthlyincome) as income_decile
from hr_employee_attrition
) hr_employee_attrition
group by income_decile
order by income_decile;

-- 24. Create a simple risk score based on tenure, performance, overtime, and work-life balance —
-- and list the top 50 high-risk employees. 

select employeenumber,performancerating,yearsatcompany,overtime,worklifebalance,
(
case when yearsatcompany < 3 then 1 else 0 end +
case when performancerating <= 2 then 1 else 0 end +
case when overtime = 'Yes' then 1 else 0 end +
case when worklifebalance <= 2 then 1 else 0 end
) as riskscore
from hr_employee_attrition
order by riskscore desc
limit 50;

select * from hr_employee_attrition;


-- 25. Create a summary view showing, for each department and job level:
-- total employees, number of leavers, attrition rate, and average monthly income.

select department,joblevel, count(*) as totalemployees,
sum(case when attrition='Yes' then 1 else 0 end) as numberofleavers,
round(sum(case when attrition='Yes' then 1 else 0 end)*100.0/count(*),2) as attritionrate,
avg(monthlyincome) as avgmonthlyincome
from hr_employee_attrition
group by department,joblevel;