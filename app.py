import streamlit as st
import snowflake.connector
import pandas as pd

# 1. PAGE CONFIGURATION
st.set_page_config(
    page_title="SmartCity Transport Dashboard",
    layout="wide",
    initial_sidebar_state="expanded"
)

# 2. CONNECT TO SNOWFLAKE
# This function caches the connection so it doesn't reconnect every time you click a button
@st.cache_resource
def init_connection():
    return snowflake.connector.connect(
        **st.secrets["snowflake"],
        client_session_keep_alive=True
    )

conn = init_connection()

# 3. HELPER FUNCTION TO RUN QUERIES
@st.cache_data(ttl=600) # Cache data for 10 mins to save costs
def run_query(query):
    with conn.cursor() as cur:
        cur.execute(query)
        return cur.fetch_pandas_all()

# 4. APP LAYOUT
st.title("🚌 SmartCity Transport Analytics")
st.markdown("Real-time operational dashboard connected to **Snowflake Data Warehouse**.")

# SIDEBAR FILTERS
st.sidebar.header("Filters")
selected_schema = st.sidebar.selectbox("Select Schema", ["ANALYTICS", "TRANSPORT"])

# TABBED INTERFACE
tab1, tab2, tab3 = st.tabs(["📈 Executive Overview", "📍 Route Performance", "📋 Data Explorer"])

# --- TAB 1: EXECUTIVE OVERVIEW ---
with tab1:
    st.header("Key Performance Indicators (KPIs)")
    
    # Fetch KPI Data
    kpi_query = """
    SELECT 
        (SELECT COUNT(*) FROM TRANSPORT.BUSES) as total_buses,
        (SELECT COUNT(*) FROM TRANSPORT.ROUTES) as total_routes,
        (SELECT COUNT(*) FROM TRANSPORT.TICKETS) as total_tickets,
        (SELECT SUM(fare) FROM TRANSPORT.TICKETS) as total_revenue
    """
    try:
        kpi_df = run_query(kpi_query)
        
        # Display Metrics in Columns
        col1, col2, col3, col4 = st.columns(4)
        col1.metric("Total Buses", kpi_df['TOTAL_BUSES'][0])
        col2.metric("Active Routes", kpi_df['TOTAL_ROUTES'][0])
        col3.metric("Tickets Sold", f"{kpi_df['TOTAL_TICKETS'][0]:,}")
        col4.metric("Total Revenue", f"${kpi_df['TOTAL_REVENUE'][0]:,.2f}")
    except Exception as e:
        st.error(f"Error fetching KPIs: {e}")

    st.divider()
    
    # Peak Hours Chart
    st.subheader("Peak Travel Hours")
    peak_query = """
    SELECT 
        HOUR(s.departure_time) as HOUR_OF_DAY,
        COUNT(t.ticket_id) as PASSENGERS
    FROM TRANSPORT.TICKETS t
    JOIN TRANSPORT.SCHEDULES s ON t.schedule_id = s.schedule_id
    GROUP BY 1 ORDER BY 1
    """
    peak_df = run_query(peak_query)
    st.bar_chart(peak_df.set_index('HOUR_OF_DAY'))

# --- TAB 2: ROUTE PERFORMANCE ---
with tab2:
    st.header("Route Efficiency Analysis")
    
    # Interactive Route Selector
    route_list_query = "SELECT route_name FROM TRANSPORT.ROUTES ORDER BY route_name"
    routes = run_query(route_list_query)
    selected_route = st.selectbox("Select a Route to Analyze:", routes['ROUTE_NAME'])
    
    # Fetch Specific Route Data using a Parameterized Query
    # Note: We use f-strings here for simplicity, but parameters are safer in production
    route_stats_query = f"""
    SELECT 
        s.schedule_date,
        COUNT(t.ticket_id) as daily_passengers,
        SUM(t.fare) as daily_revenue
    FROM TRANSPORT.ROUTES r
    JOIN TRANSPORT.BUSES b ON r.route_id = b.assigned_route_id
    JOIN TRANSPORT.SCHEDULES s ON b.bus_id = s.bus_id
    LEFT JOIN TRANSPORT.TICKETS t ON s.schedule_id = t.schedule_id
    WHERE r.route_name = '{selected_route}'
    GROUP BY s.schedule_date
    ORDER BY s.schedule_date
    """
    
    route_data = run_query(route_stats_query)
    
    if not route_data.empty:
        st.line_chart(route_data.set_index('SCHEDULE_DATE')['DAILY_REVENUE'])
        st.dataframe(route_data)
    else:
        st.info("No data available for this route yet.")

# --- TAB 3: DATA EXPLORER ---
with tab3:
    st.header("Raw Data Explorer")
    st.markdown("View the underlying data tables directly from Snowflake.")
    
    table_options = ["BUSES", "DRIVERS", "SCHEDULES", "TICKETS", "PASSENGERS"]
    selected_table = st.selectbox("Select Table:", table_options)
    
    if st.button("Load Data"):
        with st.spinner(f"Loading {selected_table}..."):
            df = run_query(f"SELECT * FROM TRANSPORT.{selected_table} LIMIT 100")
            st.dataframe(df)
            st.success(f"Loaded {len(df)} rows successfully.")