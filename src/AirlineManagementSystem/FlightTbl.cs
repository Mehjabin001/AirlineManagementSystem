using System;
using System.Data;
using System.Windows.Forms;
using System.Data.SqlClient;   

namespace AirlineManagementSystem
{
    public partial class FlightTbl : Form
    {
        public FlightTbl()
        {
            InitializeComponent();
        }

        SqlConnection Con = new SqlConnection(
    @"Data Source=(LocalDB)\MSSQLLocalDB;
      Initial Catalog=AirlineDb;
      Integrated Security=True;
      Encrypt=False;
      Connect Timeout=30");




        private void label5_Click(object sender, EventArgs e)
        {
        }

        private void label1_Click(object sender, EventArgs e)
        {
        }

        private void button1_Click(object sender, EventArgs e)
        {
            if (FcodeTb.Text == "" ||
                Fsrc.SelectedIndex == -1 ||
                FDest.SelectedIndex == -1 ||
                SeatNum.Text == "" ||
                FDate.Text == "")
            {
                MessageBox.Show("Missing Information");
            }
            else
            {
                try
                {
                    if (Con.State == ConnectionState.Open) Con.Close();
                    Con.Open();

                    SqlCommand cmd = new SqlCommand(
                        "insert into FlightTbl (Fcode, Fsrc, FDest, FDate, FCap) " +
                        "values (@Fcode, @Fsrc, @FDest, @FDate, @FCap)", Con);
                    cmd.Parameters.Add("@Fcode", SqlDbType.VarChar, 20).Value = FcodeTb.Text;
                    cmd.Parameters.Add("@Fsrc", SqlDbType.VarChar, 20).Value = Fsrc.SelectedItem.ToString();
                    cmd.Parameters.Add("@FDest", SqlDbType.VarChar, 20).Value = FDest.SelectedItem.ToString();
                    cmd.Parameters.Add("@FDate", SqlDbType.VarChar, 50).Value = FDate.Value.Date.ToString("yyyy-MM-dd");
                    cmd.Parameters.Add("@FCap", SqlDbType.Int).Value = Convert.ToInt32(SeatNum.Text);
                    cmd.ExecuteNonQuery();

                    MessageBox.Show("Flight Recorded Successfully");
                    Con.Close();
                }
                catch (Exception Ex)
                {
                    MessageBox.Show(Ex.Message);
                    if (Con.State == ConnectionState.Open) Con.Close();
                }
            }
        }

        private void button2_Click(object sender, EventArgs e)
        {
            FcodeTb.Text = "";
            SeatNum.Text = "";
            Fsrc.SelectedIndex = -1;
            FDest.SelectedIndex = -1;
            FDate.Text = "";
        }

        private void button3_Click(object sender, EventArgs e)
        {
            ViewFlights viewFlights = new ViewFlights();
            viewFlights.Show();
            this.Hide();
        }

        private void FlightTbl_Load(object sender, EventArgs e)
        {
        }
    }
}
