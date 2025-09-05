clear
import delimited "/Users/zzzlk/Desktop/province.csv"

* 调整性别代码
replace sex=sex-2 if sex==2
*调整住房编码
replace house=9 if house==1 & year==1
replace house =1 if house==4 & year==1
replace house =10 if house==2 & year==1
replace house =2 if house==5 & year==1
replace house =3 if house==7 & year==1
replace house =4 if house==6 & year==1
replace house =5 if house==3 & year==1
replace house =6 if house==9 & year==1
replace house =7 if house==10 & year==1
* 删除特定教育水平的数据
drop if (year == 2 | year == 3) & edu == 5
drop if ta==.
keep if strpos(city_pre, "市") > 0
drop if city_pre=="临沧市"
drop if city_pre=="普洱市"

* 生成treat
gen treat = .
replace treat = 1 if ta == 1 & tb == 1  // 两者均为1
replace treat = 2 if ta == 1 & tb == 0  // ta=1, tb=0
replace treat = 3 if ta == 0 & tb == 1  // ta=0, tb=1
replace treat = 4 if ta == 0 & tb == 0  // 两者均为0

* 调整教育水平数据
replace edu = edu - 1 if (year == 2 | year == 3) & edu > 5

* 生成省份ID
egen province_id = group(province)

* 生成新的处理变量
gen treat_new = (ta == 1)

* 创建交互项和时间变量
gen eduyear = edu * year
gen post = (year == 3)

* 生成年龄变量并进行调整
gen age = 2010 - birth
replace age = 2015 - birth if year != 1
replace age = age - 1 if year == 3

* 调整年份
replace year = year - 1

drop if age < 20 | age > 60

* 删除特定年龄段的数据
gen age_group = floor((age - 20) / 10)
label define age_group_label 0 "20-29" 1 "30-39" 2 "40-49" 3 "50-60"
label values age_group age_group_label

*提取职业代码
drop if occupation<100
gen first_digit_str = substr(string(occupation), 1, 1)
gen occu = real(first_digit_str)
drop if occu==9
drop if occu==7
replace occu=7 if occu==8 

/*分组
gen ind = 4 if occu == 1 
replace ind=3 if occu==2
replace ind=2 if occu==3 | occu==4
replace ind=1 if occu==5 | occu==6
replace ind =0 if occu==7 | occu==8
*/
* replace ind = 0 if ind!=1
* gen high_edu=(edu>=5)

*控制来源地
encode city_pre, gen(city_code)  
* 运行总体回归
mlogit ta i.sex  i.post##ib(3).edu i.occu i.city_code, base(0)
* 保存估计结果
estimates store mlogit_result

* 导出到 Excel
esttab mlogit_result using "mlogit_results.xlsx", ///
    cells("b(fmt(3)) se(fmt(3)) p(fmt(3))") ///
    label replace
