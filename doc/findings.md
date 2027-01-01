# What I found

I analysed 324,223 CFPB complaints (8 products, Jan to mid-Dec 2026) in MySQL. Here are the five things that stood out to me.

## 1. Only a small group of companies gets most of the complaints
There are 2,235 companies in the data, but just 59 of them account for 80% of all complaints. The top three (Capital One, JPMorgan Chase and Bank of America) alone make up 18%. So if someone had to keep an eye on this market, they could start with those 59 and cover most of the problem. (Q3)
*Keep in mind:* I'm counting complaints, not complaints per customer, because the data has no customer numbers.

## 2. Late replies are concentrated in a few companies
Across the whole data, only 3.77% of complaints get a late response. But MOHELA is at 64.7%, FinCo (Current) at 24.0% and Shellpoint Partners at 23.8%. I'd start any review with these three. (Q4)
*Keep in mind:* "Servicer under contract with Federal Student Aid" shows 100% late. That looks like a reporting quirk to me, so I left it out of my conclusions.

## 3. Some companies almost never give relief
About 16.5% of closed complaints end with some kind of relief (money or a fix). Block gives it in just 0.1% of cases, and Nelnet, Robinhood and EdFinancial are at 0.0%. On the other side, Comerica gives relief in 67.6% of its cases. I found it strange that similar complaints end so differently from one company to another. (Q5)
*Keep in mind:* Low relief doesn't prove the company did something wrong. Some complaints may simply not be valid.

## 4. Every product has one big problem that repeats
In checking and savings, 58.6% of complaints are about "Managing an account". In student loans, 58.1% are about "Dealing with your lender or servicer". In mortgages, 48.0% are about "Trouble during payment process". If a team fixed just the top issue in its product, it would remove a big chunk of complaints. (Q6)
*Keep in mind:* The issue is picked by the customer when they file, so it's not always exact.

## 5. My risk scorecard gives a short list to look at first
I scored 82 larger companies (500+ complaints) on volume, late replies and relief. 8 came out High risk, 50 Medium and 24 Low. Seven companies scored 11 out of 12: Block, MOHELA, Shellpoint, Nelnet, Robinhood, the Federal Student Aid servicer and EdFinancial. Bank of America is one of the biggest by volume but scored only 9, because it replies on time and gives relief fairly often. So being big doesn't automatically mean being risky. (Q8)
*Keep in mind:* The score is my own design. Equal weights and the band cut-offs are my choices, and NTILE can give companies with equal values different scores. The Federal Student Aid servicer's High rating rests partly on the doubtful late figure.
