import streamlit as st
import mysql.connector
import pandas as pd
from datetime import datetime

# ---------------- Database Connection ----------------
def get_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",                 # <-- change if needed
        password="123456789",     # <-- change if needed
        database="job_tracking"
    )

# ---------------- Utility Functions ----------------
def fetch_data(query, params=None):
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(query, params or ())
    rows = cursor.fetchall()
    columns = [desc[0] for desc in cursor.description]
    cursor.close()
    conn.close()
    return pd.DataFrame(rows, columns=columns)

def execute_query(query, params=None):
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(query, params or ())
    conn.commit()
    cursor.close()
    conn.close()

def execute_insert(query, params=None):
    """Execute INSERT and return the newly inserted auto-increment id."""
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(query, params or ())
    conn.commit()
    new_id = cursor.lastrowid
    cursor.close()
    conn.close()
    return new_id

# Small helpers to build dropdowns
def choices_from_df(df, label_cols, id_col):
    """
    Build {label -> id} dict from df.
    label_cols: list of column names to join for label (e.g., ["first_name","last_name"])
    id_col: primary key column (e.g., "applicant_id")
    """
    mapping = {}
    for _, row in df.iterrows():
        label = " ".join(str(row[c]) for c in label_cols if pd.notna(row[c]))
        mapping[label] = row[id_col]
    return mapping

# ---------------- Pages ----------------
def dashboard():
    st.title("📊 Job Tracking Dashboard")
    col1, col2, col3, col4 = st.columns(4)

    applicants = fetch_data("SELECT COUNT(*) AS total FROM Applicants")
    jobs = fetch_data("SELECT COUNT(*) AS total FROM Jobs")
    recruiters = fetch_data("SELECT COUNT(*) AS total FROM Recruiters")
    applications = fetch_data("SELECT COUNT(*) AS total FROM Applications")

    col1.metric("Applicants", int(applicants['total'][0]) if not applicants.empty else 0)
    col2.metric("Jobs", int(jobs['total'][0]) if not jobs.empty else 0)
    col3.metric("Recruiters", int(recruiters['total'][0]) if not recruiters.empty else 0)
    col4.metric("Applications", int(applications['total'][0]) if not applications.empty else 0)

def applicants_page():
    st.title("👨‍💼 Applicants")
    df = fetch_data("SELECT * FROM Applicants ORDER BY applicant_id DESC")
    st.dataframe(df, use_container_width=True)

    st.subheader("➕ Add New Applicant")
    first_name = st.text_input("First Name")
    last_name = st.text_input("Last Name")
    email = st.text_input("Email")
    phone = st.text_input("Phone (e.g., 01XXXXXXXXX)")
    resume_path = st.text_input("Resume Path (optional)")
    skills = st.text_area("Skills (free text)")

    if st.button("Add Applicant"):
        if not first_name or not last_name or not email:
            st.error("First name, last name, and email are required.")
        else:
            try:
                execute_insert(
                    """INSERT INTO Applicants (first_name, last_name, email, phone, resume_path, skills) 
                       VALUES (%s, %s, %s, %s, %s, %s)""",
                    (first_name, last_name, email, phone, resume_path, skills)
                )
                st.success("Applicant added successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

def jobs_page():
    st.title("💼 Jobs")
    df = fetch_data("SELECT * FROM Jobs ORDER BY job_id DESC")
    st.dataframe(df, use_container_width=True)

    st.subheader("➕ Add New Job")
    title = st.text_input("Job Title")
    department = st.text_input("Department")
    description = st.text_area("Description")
    requirements = st.text_area("Requirements")
    location = st.text_input("Location")
    salary_range = st.text_input("Salary Range")
    posted_date = st.date_input("Posted Date", datetime.now().date())
    status = st.selectbox("Status", ["Open", "Closed", "On Hold"])

    if st.button("Add Job"):
        if not title:
            st.error("Title is required.")
        else:
            try:
                execute_insert(
                    """INSERT INTO Jobs (title, department, description, requirements, location, salary_range, posted_date, status)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s)""",
                    (title, department, description, requirements, location, salary_range, str(posted_date), status)
                )
                st.success("Job added successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

def recruiters_page():
    st.title("🧑‍💼 Recruiters")
    df = fetch_data("SELECT * FROM Recruiters ORDER BY recruiter_id DESC")
    st.dataframe(df, use_container_width=True)

    st.subheader("➕ Add New Recruiter")
    first_name = st.text_input("First Name")
    last_name = st.text_input("Last Name")
    email = st.text_input("Email")
    phone = st.text_input("Phone")
    department = st.text_input("Department")
    position = st.text_input("Position")
    is_active = st.checkbox("Is Active?", value=True)

    if st.button("Add Recruiter"):
        if not first_name or not last_name or not email:
            st.error("First name, last name, and email are required.")
        else:
            try:
                execute_insert(
                    """INSERT INTO Recruiters (first_name, last_name, email, phone, department, position, is_active) 
                       VALUES (%s, %s, %s, %s, %s, %s, %s)""",
                    (first_name, last_name, email, phone, department, position, is_active)
                )
                st.success("Recruiter added successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

def applications_page():
    st.title("📑 Applications")

    # Show table
    df = fetch_data("""
        SELECT a.application_id,
               ap.first_name, ap.last_name, ap.email,
               j.title AS job_title,
               r.first_name AS rec_first, r.last_name AS rec_last,
               a.application_date, a.status, a.notes
        FROM Applications a
        JOIN Applicants ap ON a.applicant_id = ap.applicant_id
        JOIN Jobs j ON a.job_id = j.job_id
        LEFT JOIN Recruiters r ON a.recruiter_id = r.recruiter_id
        ORDER BY a.application_id DESC
    """)
    st.dataframe(df, use_container_width=True)

    st.subheader("➕ Add New Application")

    # Build dropdowns to avoid typing IDs
    jobs = fetch_data("SELECT job_id, title FROM Jobs ORDER BY title ASC")
    applicants = fetch_data("SELECT applicant_id, first_name, last_name, email FROM Applicants ORDER BY applicant_id DESC")
    recruiters = fetch_data("SELECT recruiter_id, first_name, last_name, is_active FROM Recruiters ORDER BY recruiter_id DESC")

    job_map = {row['title']: row['job_id'] for _, row in jobs.iterrows()} if not jobs.empty else {}
    applicant_map = {}
    for _, row in applicants.iterrows():
        label = f"{row['first_name']} {row['last_name']} ({row['email']})"
        applicant_map[label] = row['applicant_id']
    recruiter_map = {}
    for _, row in recruiters.iterrows():
        label = f"{row['first_name']} {row['last_name']} ({'Active' if row['is_active'] else 'Inactive'})"
        recruiter_map[label] = row['recruiter_id']

    job_choice = st.selectbox("Job", list(job_map.keys()) or ["No Jobs"])
    applicant_choice = st.selectbox("Applicant", list(applicant_map.keys()) or ["No Applicants"])
    recruiter_choice = st.selectbox("Recruiter (optional)", ["None"] + list(recruiter_map.keys()))
    status = st.selectbox("Status", ["Submitted", "Under Review", "Interview Scheduled", "Rejected", "Hired"])
    notes = st.text_area("Notes")

    if st.button("Create Application"):
        if job_choice == "No Jobs" or applicant_choice == "No Applicants":
            st.error("Please ensure there is at least one Job and one Applicant.")
        else:
            recruiter_id_val = None if recruiter_choice == "None" else recruiter_map[recruiter_choice]
            try:
                execute_insert(
                    """INSERT INTO Applications (job_id, applicant_id, recruiter_id, status, notes) 
                       VALUES (%s, %s, %s, %s, %s)""",
                    (job_map[job_choice], applicant_map[applicant_choice], recruiter_id_val, status, notes)
                )
                st.success("Application created successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

def interviews_page():
    st.title("📅 Interviews")

    df = fetch_data("""
        SELECT i.interview_id,
               a.application_id,
               CONCAT(ap.first_name,' ',ap.last_name) AS applicant,
               j.title AS job_title,
               i.interview_date, i.interviewer, i.type, i.feedback, i.result
        FROM Interviews i
        JOIN Applications a ON i.application_id = a.application_id
        JOIN Applicants ap ON a.applicant_id = ap.applicant_id
        JOIN Jobs j ON a.job_id = j.job_id
        ORDER BY i.interview_id DESC
    """)
    st.dataframe(df, use_container_width=True)

    st.subheader("➕ Schedule Interview")

    # Application dropdown
    apps = fetch_data("""
        SELECT a.application_id,
               CONCAT(ap.first_name,' ',ap.last_name,' - ', j.title) AS label
        FROM Applications a
        JOIN Applicants ap ON a.applicant_id = ap.applicant_id
        JOIN Jobs j ON a.job_id = j.job_id
        ORDER BY a.application_id DESC
    """)
    app_map = {row['label']: row['application_id'] for _, row in apps.iterrows()} if not apps.empty else {}

    app_choice = st.selectbox("Application", list(app_map.keys()) or ["No Applications"])
    interview_date = st.date_input("Date", datetime.now().date())
    interview_time = st.time_input("Time")
    interviewer = st.text_input("Interviewer")
    interview_type = st.selectbox("Type", ["Phone", "Technical", "Behavioral", "Final"])
    feedback = st.text_area("Feedback")
    result = st.selectbox("Result", ["Passed", "Failed", "Pending"])

    if st.button("Schedule Interview"):
        if app_choice == "No Applications":
            st.error("No applications available.")
        else:
            dt = f"{interview_date} {interview_time}"
            try:
                execute_insert(
                    """INSERT INTO Interviews (application_id, interview_date, interviewer, type, feedback, result) 
                       VALUES (%s, %s, %s, %s, %s, %s)""",
                    (app_map[app_choice], dt, interviewer, interview_type, feedback, result)
                )
                st.success("Interview scheduled successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

def reports_page():
    st.title("📈 Reports")

    st.subheader("Applications per Job")
    df = fetch_data("""
        SELECT j.title, COUNT(a.application_id) AS total_apps
        FROM Jobs j
        LEFT JOIN Applications a ON j.job_id = a.job_id
        GROUP BY j.title
        ORDER BY total_apps DESC, j.title ASC
    """)
    if df.empty:
        st.info("No data to chart yet.")
    else:
        st.bar_chart(df.set_index("title"))

    st.subheader("Recruiter Success Rate")
    df2 = fetch_data("""
        SELECT 
            CONCAT(r.first_name, ' ', r.last_name) AS recruiter,
            COUNT(DISTINCT a.application_id) AS total_applications,
            SUM(CASE WHEN a.status = 'Hired' THEN 1 ELSE 0 END) AS hires,
            ROUND(
                CASE 
                    WHEN COUNT(DISTINCT a.application_id) = 0 THEN 0
                    ELSE SUM(CASE WHEN a.status = 'Hired' THEN 1 ELSE 0 END) 
                         / COUNT(DISTINCT a.application_id) * 100
                END, 2
            ) AS success_rate
        FROM Recruiters r
        LEFT JOIN Applications a ON r.recruiter_id = a.recruiter_id
        WHERE r.is_active = TRUE
        GROUP BY r.recruiter_id
        ORDER BY success_rate DESC, recruiter ASC
    """)
    st.dataframe(df2, use_container_width=True)

def apply_page():
    st.title("📝 Apply for a Job")

    # --- Job Selection (only Open jobs) ---
    jobs_open = fetch_data("SELECT job_id, title FROM Jobs WHERE status='Open' ORDER BY title ASC")
    job_map_open = {row['title']: row['job_id'] for _, row in jobs_open.iterrows()} if not jobs_open.empty else {}
    job_choice = st.selectbox("Select Job", list(job_map_open.keys()) if job_map_open else ["No Open Jobs"])

    # --- Applicant Info ---
    st.subheader("Applicant Information")
    first_name = st.text_input("First Name")
    last_name = st.text_input("Last Name")
    email = st.text_input("Email")
    phone = st.text_input("Phone")
    resume_path = st.text_input("Resume Path (optional)")
    skills = st.text_area("Skills (comma-separated)")

    if st.button("Submit Application"):
        if job_choice == "No Open Jobs":
            st.error("⚠️ No jobs available at the moment.")
        elif not first_name or not last_name or not email:
            st.error("First name, last name, and email are required.")
        else:
            try:
                # Check if applicant exists by email
                existing = fetch_data("SELECT applicant_id FROM Applicants WHERE email=%s", (email,))
                if not existing.empty:
                    applicant_id = int(existing['applicant_id'][0])
                else:
                    # Create new applicant and get ID
                    applicant_id = execute_insert(
                        """INSERT INTO Applicants (first_name, last_name, email, phone, resume_path, skills)
                           VALUES (%s, %s, %s, %s, %s, %s)""",
                        (first_name, last_name, email, phone, resume_path, skills)
                    )

                # Create application (no recruiter at submission time)
                execute_insert(
                    """INSERT INTO Applications (job_id, applicant_id, recruiter_id, status, notes)
                       VALUES (%s, %s, %s, %s, %s)""",
                    (job_map_open[job_choice], applicant_id, None, "Submitted", "Application created by applicant portal")
                )

                st.success("✅ Your application has been submitted successfully!")
            except mysql.connector.Error as e:
                st.error(f"DB Error: {e}")

    st.markdown("---")
    st.subheader("🔍 Check Application Status")

    check_email = st.text_input("Enter your email")
    # All jobs list for optional filter
    jobs_all = fetch_data("SELECT job_id, title FROM Jobs ORDER BY title ASC")
    job_map_all = {row['title']: row['job_id'] for _, row in jobs_all.iterrows()} if not jobs_all.empty else {}
    job_filter = st.selectbox("Filter by Job (optional)", ["All Jobs"] + list(job_map_all.keys()))

    if st.button("Check Status"):
        if not check_email:
            st.error("Please enter your email.")
        else:
            if job_filter == "All Jobs":
                query = """
                    SELECT j.title AS job_title, a.status, a.application_date, a.notes
                    FROM Applications a
                    JOIN Applicants ap ON a.applicant_id = ap.applicant_id
                    JOIN Jobs j ON a.job_id = j.job_id
                    WHERE ap.email = %s
                    ORDER BY a.application_date DESC
                """
                params = (check_email,)
            else:
                query = """
                    SELECT j.title AS job_title, a.status, a.application_date, a.notes
                    FROM Applications a
                    JOIN Applicants ap ON a.applicant_id = ap.applicant_id
                    JOIN Jobs j ON a.job_id = j.job_id
                    WHERE ap.email = %s AND j.job_id = %s
                    ORDER BY a.application_date DESC
                """
                params = (check_email, job_map_all[job_filter])

            result = fetch_data(query, params)

            if result.empty:
                st.warning("⚠️ No applications found for this search.")
            else:
                st.success(f"Found {len(result)} application(s)")
                st.dataframe(result, use_container_width=True)

# ---------------- Main ----------------
def main():
    st.set_page_config(page_title="Job Tracking System", layout="wide")
    st.sidebar.title("📌 Navigation")
    menu = [
        "Dashboard",
        "Applicants",
        "Jobs",
        "Applications",
        "Recruiters",
        "Interviews",
        "Reports",
        "Apply for a Job",
    ]
    choice = st.sidebar.radio("Go to", menu)

    if choice == "Dashboard":
        dashboard()
    elif choice == "Applicants":
        applicants_page()
    elif choice == "Jobs":
        jobs_page()
    elif choice == "Applications":
        applications_page()
    elif choice == "Recruiters":
        recruiters_page()
    elif choice == "Interviews":
        interviews_page()
    elif choice == "Reports":
        reports_page()
    elif choice == "Apply for a Job":
        apply_page()

if __name__ == "__main__":
    main()
