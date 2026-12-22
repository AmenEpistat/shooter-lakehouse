EXPLAIN ANALYZE
WITH sessions AS (SELECT
                        CAST(started_at AS DATE) AS dt,
                        user_id,
                        COUNT(*) AS sessions_cnt,
                        COALESCE(SUM(
                            date_diff('second', started_at, ended_at)
                        ), 0) AS playtime_sec
                    FROM fact_sessions
                    GROUP BY CAST(started_at AS DATE), user_id
                ),

                matches AS (
                    SELECT
                        CAST(match_started_at AS DATE) AS dt,
                        user_id,
                        COUNT(*) AS matches_cnt,
                        SUM(kills) AS kills,
                        SUM(deaths) AS deaths,
                        COUNT_IF(is_win) AS wins
                    FROM fact_match_players
                    GROUP BY CAST(match_started_at AS DATE), user_id
                ),

                payments AS (
                    SELECT
                        CAST(paid_at AS DATE) AS dt,
                        user_id,
                        SUM(amount_usd) AS revenue_usd
                    FROM fact_payments
                    WHERE is_refunded = false
                    GROUP BY CAST(paid_at AS DATE), user_id
                )

                SELECT
                    s.dt,
                    s.user_id,
                    CAST(s.sessions_cnt AS INTEGER),
                    s.playtime_sec,
                    CAST(COALESCE(m.matches_cnt, 0) AS INTEGER),
                    CAST(COALESCE(m.kills, 0) AS INTEGER),
                    CAST(COALESCE(m.deaths, 0) AS INTEGER),
                    CAST(COALESCE(m.wins, 0) AS INTEGER),
                    CAST(COALESCE(p.revenue_usd, 0) AS DECIMAL(12,2))

                FROM sessions s

                JOIN dim_users u
                    ON s.user_id = u.user_id

                LEFT JOIN matches m
                    ON s.user_id = m.user_id
                    AND s.dt = m.dt

                LEFT JOIN payments p
                    ON s.user_id = p.user_id
                    AND s.dt = p.dt

                WHERE u.is_bot = false
                    AND u.is_test = false;
